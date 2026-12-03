//! Lifted Advance Wars tilemap buffer, cursor position & display control helpers.

const std = @import("std");
const rt = @import("runtime");
const abi = @import("abi.zig");
const ai = @import("ai.zig");
const battle = @import("battle.zig");
const bios = @import("bios.zig");
const campaign = @import("campaign.zig");
const clusters_low_2 = @import("legacy/clusters_low_2.zig");
const co = @import("co.zig");
const dispatch = @import("dispatch.zig");
const dma = @import("dma.zig");
const hal = @import("hal.zig");
const hw = @import("hw.zig");
const low_peel_1 = @import("legacy/low_peel_1.zig");
const low_peel_10 = @import("legacy/low_peel_10.zig");
const low_peel_11 = @import("legacy/low_peel_11.zig");
const low_peel_14 = @import("legacy/low_peel_14.zig");
const low_peel_15 = @import("legacy/low_peel_15.zig");
const low_peel_2 = @import("legacy/low_peel_2.zig");
const low_peel_3 = @import("legacy/low_peel_3.zig");
const low_peel_4 = @import("legacy/low_peel_4.zig");
const low_peel_6 = @import("legacy/low_peel_6.zig");
const low_peel_8 = @import("legacy/low_peel_8.zig");
const math = @import("math.zig");
const mem = @import("mem.zig");
const menu = @import("menu.zig");
const pathfinding = @import("pathfinding.zig");
const proc = @import("proc.zig");
const sound = @import("sound.zig");
const state = @import("state.zig");
const turn = @import("turn.zig");
const types = @import("types.zig");
const ui = @import("ui.zig");
const unit = @import("unit.zig");

/// Blank tile index (`0xBA << 1`) written into BG tilemap buffers (`0x0201_3340`).
pub const blank_tile_entry: u16 = 0x0174;

/// Typed cross-module bridge writing into a map tile grid layer (`setMapTerrainTile` / `0x08000D68`).
pub inline fn writeTileGridCall(comptime ret_addr: u32) bool {
    return abi.call(setMapTerrainTile, ret_addr);
}

/// Typed cross-module bridge reading from a map tile grid layer (`setMapFogOverlayByte` / `0x08000E04`).
pub inline fn readTileGridCall(comptime ret_addr: u32) bool {
    return abi.call(setMapFogOverlayByte, ret_addr);
}

/// Typed cross-module bridge querying a map tile attribute (`isMapTileFogClear` / `0x080011E4`).
pub inline fn queryTileAttrCall(comptime ret_addr: u32) bool {
    return abi.call(isMapTileFogClear, ret_addr);
}

/// Typed cross-module bridge updating a tile overlay grid cell (`func_0800E698`).
pub inline fn updateTileOverlayCall(comptime ret_addr: u32) bool {
    return abi.call(low_peel_10.func_0800E698, ret_addr);
}

/// Convert tile coordinate (`16px` per map cell) to pixel coordinate.
pub inline fn tileToPx(tile: u16) u16 {
    return tile << 4;
}

/// Compute byte offset inside a 32x32 halfword tilemap (`0x40` bytes/row) relative to `(cam_x, cam_y)`.
pub inline fn wrappedTilemapByteOffset(tile_x: u16, tile_y: u16, cam_x: u16, cam_y: u16) u32 {
    return hal.video.wrappedTilemapByteOffset(tile_x, tile_y, cam_x, cam_y);
}

/// Write a 2x2 tile block into a 32x32 halfword tilemap (`0x40` bytes per row).
pub inline fn writeMetaTile2x2(base: u32, tl: u16, tr: u16, bl: u16, br: u16) void {
    hal.video.writeMetaTile2x2(base, tl, tr, bl, br);
}

/// Clear a 2x2 meta-tile at `(r0, r1)` in BG tilemap buffer `0x0201_3340` relative to active camera (`0x0801FD98`).
pub fn clearMapMetaTile2x2() callconv(.c) void {
    if (!abi.enter(0x0801FD98)) return;
    abi.fetches(38);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const cam = mem.readCameraState();
    const cell_off = wrappedTilemapByteOffset(@truncate(rt.r[0]), @truncate(rt.r[1]), cam.cam_x, cam.cam_y);
    const buf_base = abi.read32(0x0801FDE4);

    writeMetaTile2x2(cell_off +% buf_base, blank_tile_entry, blank_tile_entry, blank_tile_entry, blank_tile_entry);

    rt.r[1] = cell_off +% (buf_base +% 0x40);
    rt.r[2] = buf_base +% 0x42;
    rt.r[3] = blank_tile_entry;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.updateNz(blank_tile_entry);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Fill the entire map reachability grid (`addr.reachability_rows`) with `fill_val` (`0x0801D048`).
pub fn fillReachabilityGridNative(fill_val: u8) void {
    const ws = mem.cameraStateAddr();
    const width: u32 = mem.readU16(ws);
    const height: u32 = mem.readU16(ws +% 2);
    var y: u32 = 0;
    while (y < height) : (y += 1) {
        const row = mem.readU32(types.addr.reachability_rows +% (y << 2));
        var x: u32 = 0;
        while (x < width) : (x += 1) {
            mem.writeU8(row +% x, fill_val);
        }
    }
}

/// Fill the entire map reachability grid (`addr.reachability_rows`) with `u8(r0)` (`0x0801D048`).
pub fn fillReachabilityGrid() callconv(.c) void {
    if (!abi.enter(0x0801D048)) return;
    abi.fetches(11);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[7]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const fill_val: u8 = @truncate(rt.r[0]);
    rt.r[4] = fill_val;
    const cam_ptr = types.addr.camera_state_ptr;
    rt.r[6] = cam_ptr;
    var height: u32 = mem.readU16(mem.readU32(cam_ptr) +% 2);
    var y: u32 = 0;
    rt.r[2] = 0;
    rt.cpuSub(null, 0, height, true);
    if (!(rt.CPU_N == rt.CPU_V)) {
        abi.fetches(4);
        rt.r[5] = cam_ptr;
        rt.r[7] = types.addr.reachability_rows;
        while (true) {
            abi.fetches(8);
            var x: u32 = 0;
            const width: u32 = mem.readU16(mem.readU32(cam_ptr));
            const next_y = y +% 1;
            rt.cpuSub(null, 0, width, true);
            if (!(rt.CPU_N == rt.CPU_V)) {
                abi.fetches(4);
                const row_ptr_addr = types.addr.reachability_rows +% (y << 2);
                while (true) {
                    abi.fetches(10);
                    mem.writeReachability(x, y, fill_val);
                    x +%= 1;
                    rt.cpuSub(null, x, width, true);
                    if (rt.CPU_N == rt.CPU_V) break;
                }
                rt.r[0] = width;
                rt.r[1] = x;
                rt.r[2] = row_ptr_addr;
                rt.r[3] = next_y;
            } else {
                rt.r[0] = width;
                rt.r[1] = 0;
                rt.r[3] = next_y;
            }
            abi.fetches(7);
            y = next_y;
            height = mem.readU16(mem.readU32(cam_ptr) +% 2);
            rt.cpuSub(null, y, height, true);
            if (rt.CPU_N == rt.CPU_V) break;
        }
        rt.r[2] = y;
    }

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[7] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Native Zig helper updating the BG2 reachability 2x2 highlight tile at map `(tx, ty)` (`0x080201D8`).
pub fn updateReachabilityHighlightTileNative(tx: u16, ty: u16) void {
    const cam = mem.readCameraState();
    const dst = wrappedTilemapByteOffset(tx, ty, cam.cam_x, cam.cam_y) +% types.addr.bg2_reach_tilemap_buf;
    const cost: i32 = mem.readReachability(tx, ty);
    if (cost < 0) {
        writeMetaTile2x2(dst, blank_tile_entry, blank_tile_entry, blank_tile_entry, blank_tile_entry);
    } else {
        writeMetaTile2x2(dst, types.reach_tile_tl, types.reach_tile_tr, types.reach_tile_bl, types.reach_tile_br);
    }
}

/// Update the BG2 reachability 2x2 highlight tile at map `(u16 r0, u16 r1)` (`0x080201D8`).
pub fn updateReachabilityHighlightTile() callconv(.c) void {
    if (!abi.enter(0x080201D8)) return;
    if (comptime hal.config.is_native) {
        updateReachabilityHighlightTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(34);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tx: u16 = @truncate(rt.r[0]);
    const ty: u16 = @truncate(rt.r[1]);
    const cam = mem.readCameraState();
    const dst = wrappedTilemapByteOffset(tx, ty, cam.cam_x, cam.cam_y) +% types.addr.bg2_reach_tilemap_buf;
    const cost: i32 = mem.readReachability(tx, ty);
    rt.cpuSub(null, @bitCast(cost), 0, true);
    if (rt.CPU_N != rt.CPU_V) {
        abi.fetches(12);
        writeMetaTile2x2(dst, blank_tile_entry, blank_tile_entry, blank_tile_entry, blank_tile_entry);
        rt.r[2] = types.addr.reachability_rows;
        rt.r[3] = dst;
        rt.r[1] = dst +% 0x42;
        rt.cpuAdd(&rt.r[0], blank_tile_entry, 0, true);
    } else {
        abi.fetches(16);
        writeMetaTile2x2(dst, types.reach_tile_tl, types.reach_tile_tr, types.reach_tile_bl, types.reach_tile_br);
        rt.r[2] = types.reach_tile_bl;
        rt.r[3] = types.reach_tile_br;
        rt.r[1] = dst +% 0x42;
        rt.cpuAdd(&rt.r[0], types.reach_tile_br, 0, true);
    }

    abi.fetches(6);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Native Zig helper setting both tile and pixel cursors.
pub fn setMapCursorTileAndPixelNative(tx: u16, ty: u16) void {
    mem.writeCursorTile(tx, ty);
    mem.writeCursorPx(tileToPx(tx), tileToPx(ty));
}

/// Native Zig helper setting pixel cursor coordinates.
pub fn setMapCursorPixelNative(px: u16, py: u16) void {
    mem.writeCursorPx(px, py);
}

/// Native Zig helper synchronizing pixel cursor from tile cursor.
pub fn syncMapCursorPixelFromTileNative() void {
    const tile = mem.readCursorTile();
    mem.writeCursorPx(tileToPx(tile.x), tileToPx(tile.y));
}

/// Native Zig helper saving the active tile cursor.
pub fn saveMapCursorTileNative() void {
    const tile = mem.readCursorTile();
    mem.writeSavedCursorTile(tile.x, tile.y);
}

/// Native Zig helper restoring the saved tile cursor to `dst_tile_addr` and syncing pixels.
pub fn restoreMapCursorTileNative(dst_tile_addr: u32) void {
    const saved = mem.readSavedCursorTile();
    mem.writeU16(dst_tile_addr, saved.x);
    mem.writeU16(dst_tile_addr +% 2, saved.y);
    mem.writeCursorPx(tileToPx(saved.x), tileToPx(saved.y));
}

/// Set both tile cursor (`0x0300_36A4`) and pixel cursor (`0x0300_36A0`) from `(u16 r0, u16 r1)` (`0x08020538`).
pub fn setMapCursorTileAndPixel() callconv(.c) void {
    if (!abi.enter(0x08020538)) return;
    if (comptime hal.config.is_native) {
        setMapCursorTileAndPixelNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(15);
    const tx: u16 = @truncate(rt.r[0]);
    const ty: u16 = @truncate(rt.r[1]);
    mem.writeCursorTile(tx, ty);
    rt.r[2] = types.addr.cursor_x_px;
    const px = tileToPx(tx);
    const py = tileToPx(ty);
    abi.setRegNz(&rt.r[0], px);
    abi.setRegNz(&rt.r[1], py);
    mem.writeCursorPx(px, py);
    abi.retLr();
}

/// Write pixel cursor coordinates `(x, y)` to `0x0300_36A0` (`0x0802055C`).
pub fn setMapCursorPixel() callconv(.c) void {
    if (!abi.enter(0x0802055C)) return;
    if (comptime hal.config.is_native) {
        setMapCursorPixelNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    abi.fetches(6);
    mem.writeCursorPx(@truncate(rt.r[0]), @truncate(rt.r[1]));
    rt.r[2] = types.addr.cursor_x_px;
    abi.retLr();
}

/// Sync pixel cursor (`0x0300_36A0`) = tile cursor (`0x0300_36A4`) * 16 (`0x08020568`).
pub fn syncMapCursorPixelFromTile() callconv(.c) void {
    if (!abi.enter(0x08020568)) return;
    if (comptime hal.config.is_native) {
        syncMapCursorPixelFromTileNative();
        abi.retLr();
        return;
    }
    abi.fetches(11);
    const tile = mem.readCursorTile();
    const px = tileToPx(tile.x);
    const py = tileToPx(tile.y);
    mem.writeCursorPx(px, py);
    rt.r[3] = tile.x;
    rt.r[2] = types.addr.cursor_x_px;
    rt.r[1] = tile.y;
    abi.setRegNz(&rt.r[0], py);
    abi.retLr();
}

/// Save active cursor tile (`0x0300_36A4`) into `addr.saved_cursor_tile` (`0x0300_4444`) (`0x08021E04`).
pub fn saveMapCursorTile() callconv(.c) void {
    if (!abi.enter(0x08021E04)) return;
    if (comptime hal.config.is_native) {
        saveMapCursorTileNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    const tile = mem.readCursorTile();
    mem.writeSavedCursorTile(tile.x, tile.y);
    rt.r[2] = types.addr.saved_cursor_tile;
    rt.r[1] = types.addr.cursor_tile_x;
    rt.r[0] = tile.y;
    abi.retLr();
}

fn restoreSavedCursorTo(dst_tile_addr: u32) void {
    abi.fetches(13);
    const saved = mem.readSavedCursorTile();
    mem.writeU16(dst_tile_addr, saved.x);
    mem.writeU16(dst_tile_addr +% 2, saved.y);
    rt.r[2] = types.addr.cursor_x_px;
    const px = tileToPx(saved.x);
    const py = tileToPx(saved.y);
    abi.setRegNz(&rt.r[0], px);
    abi.setRegNz(&rt.r[1], py);
    mem.writeCursorPx(px, py);
    abi.retLr();
}

/// Restore `addr.saved_cursor_tile` into `addr.cursor_tile_x` and sync pixel cursor (`0x08021E1C`).
pub fn restoreMapCursorTile() callconv(.c) void {
    if (!abi.enter(0x08021E1C)) return;
    if (comptime hal.config.is_native) {
        restoreMapCursorTileNative(types.addr.cursor_tile_x);
        abi.retLr();
        return;
    }
    abi.fetches(3);
    rt.r[2] = types.addr.cursor_tile_x;
    restoreSavedCursorTo(rt.r[2]);
}

/// Restore `addr.saved_cursor_tile` into `r2` tile destination and sync pixel cursor (`0x08021E1E`).
pub fn restoreMapCursorTileTo() callconv(.c) void {
    if (!abi.enter(0x08021E1E)) return;
    if (comptime hal.config.is_native) {
        restoreMapCursorTileNative(rt.r[2]);
        abi.retLr();
        return;
    }
    restoreSavedCursorTo(rt.r[2]);
}

/// Return pointer to map workspace metadata at `+0x4722` (`0x080227EC`).
pub fn getMapWorkspaceMetaPtr() callconv(.c) void {
    if (!abi.enter(0x080227EC)) return;
    abi.fetches(7);
    rt.r[0] = mem.cameraStateAddr();
    rt.r[1] = types.map_meta_4722_off;
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    abi.retLr();
}

/// Read `u8` metadata flag at map workspace `+0x473B` (`0x08022800`).
pub fn func_08022800() callconv(.c) void {
    if (!abi.enter(0x08022800)) return;
    abi.fetches(8);
    rt.r[0] = mem.cameraStateAddr();
    rt.r[1] = types.map_meta_473b_off;
    rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
    rt.r[0] = mem.readU8(rt.r[0]);
    abi.retLr();
}

/// Store `[r0 + 0x2F]` byte into `[*(0x0828_C05C) + 0x0A]` (`0x08033108`).
pub fn func_08033108() callconv(.c) void {
    if (!abi.enter(0x08033108)) return;
    abi.fetches(8);
    const target = abi.read32(abi.read32(0x08033114));
    const val = abi.read8(rt.r[0] +% 0x2F);
    abi.write16(target +% 0xA, val);
    rt.r[1] = target;
    rt.r[0] = val;
    abi.retLr();
}

/// Configure battle/map display control flags and blend parameters (`0x08033E28`).
pub fn func_08033E28() callconv(.c) void {
    if (!abi.enter(0x08033E28)) return;
    abi.fetches(57);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);

    const dispcnt_hi_addr = abi.read32(0x08033E98);
    abi.write8(dispcnt_hi_addr +% 1, abi.read8(dispcnt_hi_addr +% 1) | 0x20);
    abi.write8(abi.read32(0x08033E9C), 0x5E);
    abi.write8(abi.read32(0x08033EA0), 0xDC);
    abi.write8(abi.read32(0x08033EA4), 0x20);
    abi.write8(abi.read32(0x08033EA8), 0x80);

    const bldcnt_lo_addr = abi.read32(0x08033EAC);
    const bld_lo: u32 = (abi.read8(bldcnt_lo_addr) | 0x1F) & @as(u32, @bitCast(-@as(i32, 0x21)));
    abi.write8(bldcnt_lo_addr, @truncate(bld_lo));

    const bldcnt_hi_addr = abi.read32(0x08033EB0);
    const bld_hi: u32 = (((0x01 | abi.read8(bldcnt_hi_addr)) & @as(u32, @bitCast(-@as(i32, 3)))) | 0x3C);
    abi.write8(bldcnt_hi_addr, @truncate(bld_hi));

    rt.r[8] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;

    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[0] = lr_val;
    rt.r[1] = bld_hi;
    rt.r[2] = bldcnt_hi_addr;
    rt.r[3] = 0x10;
    rt.updateNz(bld_hi);
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Apply `(dx, dy)` deltas from `[r0 + 0x1E]` and `[r0 + 0x20]` to scroll globals `0x0300_1D48` / `0x0300_0DBC` (`0x0803B73C`).
pub fn applyMapScrollDelta() callconv(.c) void {
    if (!abi.enter(0x0803B73C)) return;
    abi.fetches(13);
    const scroll_x_addr = abi.read32(0x0803B754);
    const cur_x = abi.read16(scroll_x_addr);
    const dx = abi.read16(rt.r[0] +% 0x1E);
    abi.write16(scroll_x_addr, cur_x +% dx);

    const scroll_y_addr = abi.read32(0x0803B758);
    const cur_y = abi.read16(scroll_y_addr);
    const dy = abi.read16(rt.r[0] +% 0x20);
    const next_y: u32 = @as(u32, cur_y) +% dy;
    abi.write16(scroll_y_addr, @truncate(next_y));

    rt.r[3] = dx;
    rt.r[2] = scroll_y_addr;
    rt.r[1] = next_y;
    rt.r[0] = dy;
    abi.retLr();
}

/// Sync pixel cursor (`0x0300_36A0`) from object `obj.0x24`, `(obj.0x22 << 4) + obj.0x26` (`0x080191E8`).
pub fn func_080191E8() callconv(.c) void {
    if (!abi.enter(0x080191E8)) return;
    abi.fetches(15);
    abi.pushLr();
    const obj = rt.r[0];
    const x: u32 = @bitCast(abi.signExtend16(abi.read16(obj +% 0x24)));
    const y_base: i32 = abi.signExtend16(abi.read16(obj +% 0x22)) << 4;
    const y_off: i32 = abi.read16(obj +% 0x26);
    const y_val: u32 = @bitCast(@as(i32, @as(i16, @truncate(y_base +% y_off))));
    rt.r[3] = 0x22;
    rt.r[2] = x;
    abi.setRegNz(&rt.r[1], y_val);
    rt.r[0] = x;
    if (!abi.call(setMapCursorPixel, 0x08019203)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload map tiles (`0x080A_4698 -> 0x0600_2E00`, `0x80` words) and clear `obj.0x20` (`0x080202A0`).
pub fn func_080202A0() callconv(.c) void {
    if (!abi.enter(0x080202A0)) return;
    abi.fetches(9);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x080202B8);
    rt.r[1] = abi.read32(0x080202BC);
    abi.setRegNz(&rt.r[2], 0x80);
    if (!dma.enqueueOrCopyAbiCall(0x080202AF)) return;
    abi.fetches(7);
    abi.write16(rt.r[4] +% 0x20, 0);
    abi.setRegNz(&rt.r[0], 0);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Load palette from `0x080A_22F8[( *(0x0300_4358) >> 1 & 7 ) * 2]` to slot `0x210` (`0x10` bytes) (`0x08020510`).
pub fn func_08020510() callconv(.c) void {
    if (!abi.enter(0x08020510)) return;
    abi.fetches(16);
    abi.pushLr();
    const state_word = abi.read32(abi.read32(0x08020530));
    const idx = (state_word >> 1) & 7;
    const pal_base = abi.read32(0x08020534);
    rt.r[0] = (idx << 1) +% pal_base;
    rt.r[1] = 0x210;
    abi.setRegNz(&rt.r[2], 0x10);
    if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802052D)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn clearMapRegion0FBEC(comptime pool_ref: u32, comptime ret_addr: u32) void {
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(pool_ref);
    if (!abi.call(low_peel_3.func_0800FBEC, ret_addr)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear map overlay region `0x0802C64C` via `0x0800FBEC` (`0x0802C640`).
pub fn func_0802C640() callconv(.c) void {
    if (!abi.enter(0x0802C640)) return;
    clearMapRegion0FBEC(0x0802C64C, 0x0802C649);
}

/// Clear map overlay region `0x0802C65C` via `0x0800FBEC` (`0x0802C650`).
pub fn func_0802C650() callconv(.c) void {
    if (!abi.enter(0x0802C650)) return;
    clearMapRegion0FBEC(0x0802C65C, 0x0802C659);
}

/// Spawn `0x080380AC` map/FX proc via `0x080131E0` (`0x0803809C`).
pub fn func_0803809C() callconv(.c) void {
    if (!abi.enter(0x0803809C)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080380AC);
    abi.setRegNz(&rt.r[1], 0);
    if (!abi.call(low_peel_3.func_080131E0, 0x080380A7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear `32`-byte row `u16(r0)` of map/palette staging via `0x0800FE24` (`0x08038C70`).
pub fn func_08038C70() callconv(.c) void {
    if (!abi.enter(0x08038C70)) return;
    abi.fetches(11);
    abi.pushLr();
    const row_off = (rt.r[0] & 0xFFFF) << 5;
    rt.r[0] = abi.read32(0x08038C88);
    rt.r[1] = row_off +% abi.read32(0x08038C8C);
    if (!dma.copyVramCheckedCall(0x08038C83)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Map lookup index `u8(r0)` through `0x08038FB0` table and forward to `0x08038E10` (`0x08038F9C`).
pub fn func_08038F9C() callconv(.c) void {
    if (!abi.enter(0x08038F9C)) return;
    abi.fetches(10);
    abi.pushLr();
    const table = abi.read32(0x08038FB0);
    rt.r[0] = abi.read8((rt.r[0] & 0xFF) +% table);
    if (!abi.call(low_peel_11.func_08038E10, 0x08038FAD)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Spawn `0x08039018` proc storing `r0` pointer at `proc->+0x18` (`0x08039004`).
pub fn func_08039004() callconv(.c) void {
    if (!abi.enter(0x08039004)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[4] = rt.r[0];
    rt.r[0] = abi.read32(0x08039018);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x08039011)) return;

    abi.fetches(6);
    abi.write32(rt.r[0] +% 0x18, rt.r[4]);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// End `0x08039028` map overlay proc (`0x0803901C`).
pub fn func_0803901C() callconv(.c) void {
    if (!abi.enter(0x0803901C)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08039028);
    if (!proc.killProcByCallbackCall(0x08039025)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear/reset tilemap buffer `0x08039190` via `0x0800FC9C` (`0x08039184`).
pub fn func_08039184() callconv(.c) void {
    if (!abi.enter(0x08039184)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read32(0x08039190);
    if (!abi.call(low_peel_3.func_0800FC9C, 0x0803918D)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Upload 2-byte scroll/cursor icon into BG VRAM slot via `0x08011398` (`0x08039194`).
pub fn func_08039194() callconv(.c) void {
    if (!abi.enter(0x08039194)) return;
    abi.fetches(19);
    abi.pushLr();
    const src_off = (abi.read32(abi.read32(0x080391BC)) & 0x3C) >> 1;
    rt.r[0] = src_off +% abi.read32(0x080391C0);
    rt.r[1] = ((abi.read32(abi.read32(0x080391C4)) << 5) +% 0x1C) & 0xFFFF;
    abi.setRegNz(&rt.r[2], 2);
    if (!abi.call(dma.copyPaletteShadowAndHw, 0x080391B7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Store map cursor `(r0+0x20, r0+0x22)` into `(0x0803B3C4, 0x0803B3C8)` and enqueue `0x08015824` (`0x0803B3A8`).
pub fn func_0803B3A8() callconv(.c) void {
    if (!abi.enter(0x0803B3A8)) return;
    abi.fetches(13);
    abi.pushLr();
    abi.write16(abi.read32(0x0803B3C4), abi.read16(rt.r[0] +% 0x20));
    abi.write16(abi.read32(0x0803B3C8), abi.read16(rt.r[0] +% 0x22));
    rt.r[0] = abi.read32(0x0803B3CC);
    abi.setRegNz(&rt.r[1], 1);
    if (!abi.call(low_peel_6.func_08015824, 0x0803B3BF)) return;
    abi.fetches(4);
    abi.popReturn();
}

fn popReturnR1Map() void {
    const lr_val = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[1] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Prepare tile/window `0x08019A0C` and apply `0x08019424` with 4 `u16` args (`0x080193E4`).
pub fn func_080193E4() callconv(.c) void {
    if (!abi.enter(0x080193E4)) return;
    abi.fetches(21);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    const saved_r4 = rt.r[4];
    const saved_r5 = rt.r[5];
    const saved_r6 = rt.r[6];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 8;

    const a0 = rt.r[0];
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    const a4 = abi.read32(rt.r[13] +% 0x1C) & 0xFFFF;
    rt.r[8] = a0;
    rt.r[5] = a1;
    rt.r[6] = a2;
    rt.r[3] = a3;
    rt.r[4] = a4;
    rt.updateNz(a4);
    abi.write32(rt.r[13] +% 4, a3);
    if (!abi.call(state.func_08019A0C, 0x0801940B)) return;

    abi.fetches(9);
    abi.write32(rt.r[13], a4);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = abi.read32(rt.r[13] +% 4);
    if (!abi.call(low_peel_14.func_08019424, 0x08019419)) return;

    abi.fetches(8);
    rt.r[13] +%= 8;
    const r8_pop = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = r8_pop;
    rt.r[3] = r8_pop;
    rt.r[4] = saved_r4;
    rt.r[5] = saved_r5;
    rt.r[6] = saved_r6;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnR1Map();
}

/// Prepare tile/window `0x08019A0C` and forward to `func_080193E4(..., 0)` (`0x080195AC`).
pub fn func_080195AC() callconv(.c) void {
    if (!abi.enter(0x080195AC)) return;
    abi.fetches(18);
    abi.pushLr();
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);
    rt.r[13] -%= 4;

    const a0 = rt.r[0];
    const a1 = rt.r[1] & 0xFFFF;
    const a2 = rt.r[2] & 0xFFFF;
    const a3 = rt.r[3] & 0xFFFF;
    rt.r[8] = a0;
    rt.r[4] = a1;
    rt.r[5] = a2;
    rt.r[6] = a3;
    rt.updateNz(a3);
    if (!abi.call(state.func_08019A0C, 0x080195CD)) return;

    abi.fetches(10);
    abi.write32(rt.r[13], 0);
    rt.r[0] = a0;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    if (!abi.call(func_080193E4, 0x080195DD)) return;

    abi.fetches(8);
    rt.r[13] +%= 4;
    const r8_pop = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = r8_pop;
    rt.r[3] = r8_pop;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    popReturnR1Map();
}

fn uploadBgCharSlotFromDispcnt(comptime src_ref: u32, comptime ctrl_ref: u32, comptime base_ref: u32, comptime ret_addr: u32) bool {
    const ctrl_val = abi.read32(abi.read32(ctrl_ref));
    const char_bank = ((ctrl_val << 28) >> 30) << 14;
    const dst = char_bank +% abi.read32(base_ref);
    rt.r[0] = abi.read32(src_ref);
    rt.r[1] = dst;
    rt.r[2] = abi.read32(base_ref);
    return abi.call(low_peel_3.func_0800FE24, ret_addr);
}

/// Decompress map tileset `[0x080199C8]` into active BG char bank and apply `0x0801990C(u16(r0))` (`0x080199A0`).
pub fn func_080199A0() callconv(.c) void {
    if (!abi.enter(0x080199A0)) return;
    abi.fetches(16);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[4] = rt.r[0] & 0xFFFF;
    rt.updateNz(rt.r[4]);
    if (!uploadBgCharSlotFromDispcnt(0x080199C8, 0x080199CC, 0x080199D0, 0x080199BD)) return;

    abi.fetches(5);
    rt.r[0] = rt.r[4];
    if (!abi.call(low_peel_6.func_0801990C, 0x080199C3)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Decompress map tileset `[0x080199F8]` and DMA `0x20`-byte palette (`[0x08019A04] -> [0x08019A08]`) (`0x080199D4`).
pub fn func_080199D4() callconv(.c) void {
    if (!abi.enter(0x080199D4)) return;
    abi.fetches(13);
    abi.pushLr();
    if (!uploadBgCharSlotFromDispcnt(0x080199F8, 0x080199FC, 0x08019A00, 0x080199EB)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08019A04);
    rt.r[1] = abi.read32(0x08019A08);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.enqueueOrCopyAbiCall(0x080199F5)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Forward packed map tilemap write `(base + x*2 + y*64)` to `0x0801FB14` with fixed flags (`0x0801FD54`).
pub fn func_0801FD54() callconv(.c) void {
    if (!abi.enter(0x0801FD54)) return;
    abi.fetches(32);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 0x10;

    const x_off = (rt.r[1] << 16) >> 15;
    const y_off = (rt.r[2] << 16) >> 10;
    const a1 = rt.r[3] & 0xFF;
    const a2 = abi.read32(rt.r[13] +% 0x20) & 0xFFFF;
    const a3 = abi.read32(rt.r[13] +% 0x24) & 0xFF;
    const stack_flag = abi.read32(rt.r[13] +% 0x28) & 0xFF;

    abi.write32(rt.r[13], stack_flag);
    abi.write32(rt.r[13] +% 4, 0);
    abi.write32(rt.r[13] +% 8, 0);
    abi.write32(rt.r[13] +% 0xC, 1);
    rt.r[0] = rt.r[0] +% x_off +% y_off;
    rt.r[1] = a1;
    rt.r[2] = a2;
    rt.r[3] = a3;
    rt.r[4] = stack_flag;
    rt.r[5] = a1;
    rt.r[6] = a2;
    if (!abi.call(drawUnitMapMetaTile, 0x0801FD91)) return;

    abi.fetches(6);
    rt.r[13] +%= 0x10;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Write a 2x2 BG tilemap block (`[0x08020008]`) at wrapped viewport tile `(r0, r1)` (`0x0801FFB8`).
pub fn func_0801FFB8() callconv(.c) void {
    if (!abi.enter(0x0801FFB8)) return;
    abi.fetches(41);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const cam = abi.read32(abi.read32(0x08020000));
    const cam_x = abi.read16(cam +% 0xC);
    const cam_y = abi.read16(cam +% 0xE);
    const base = abi.read32(0x08020004);
    const val: u16 = @truncate(abi.read32(0x08020008));

    const off = wrappedTilemapByteOffset(@truncate(rt.r[0]), @truncate(rt.r[1]), cam_x, cam_y);
    abi.write16(base +% off, val);
    abi.write16(base +% off +% 2, val);
    abi.write16(base +% off +% 0x40, val);
    abi.write16(base +% off +% 0x42, val);

    rt.r[0] = base +% off +% 0x42;
    rt.r[1] = base +% off +% 0x40;
    rt.r[2] = base +% 0x42;
    rt.r[3] = val;
    rt.r[4] = abi.read32(0x08020008);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn configMapWindowBlendRegs(
    comptime disp_ref: u32,
    comptime reg_a: u32,
    comptime reg_b: u32,
    comptime reg_c: u32,
    comptime reg_d: u32,
    comptime bg_a: u32,
    comptime bg_b: u32,
    bg0_prio: u8,
    bg1_prio: u8,
    bg2_prio: u8,
    t1_mask: u8,
    t2_mask: u8,
    val_a: u16,
    val_b: u16,
    save_r5: bool,
    mid_fetches: u32,
    comptime ret1: u32,
    comptime ret2: u32,
) void {
    abi.fetches(30);
    abi.pushLr();
    rt.r[13] -%= 4;
    if (save_r5) {
        abi.write32(rt.r[13], rt.r[5]);
        rt.r[13] -%= 4;
    }
    abi.write32(rt.r[13], rt.r[4]);

    const mask_fc: u8 = 0xFC;
    const p0 = abi.read32(disp_ref);
    abi.write8(p0, (abi.read8(p0) & mask_fc) | bg0_prio);
    const p1 = abi.read32(reg_a);
    abi.write8(p1, (abi.read8(p1) & mask_fc) | bg1_prio);
    const p2 = abi.read32(reg_b);
    abi.write8(p2, (abi.read8(p2) & mask_fc) | bg2_prio);
    const p3 = abi.read32(reg_c);
    abi.write8(p3, abi.read8(p3) | 3);
    if (!abi.call(hw.clearWindowShadows, ret1)) return;

    abi.fetches(mid_fetches);
    const ctrl = abi.read32(reg_d);
    abi.write8(ctrl, (abi.read8(ctrl) & 0x3F) | 0x40 | t1_mask);
    abi.write8(ctrl +% 1, abi.read8(ctrl +% 1) | t2_mask);
    abi.write16(abi.read32(bg_a), val_a);
    abi.write16(abi.read32(bg_b), val_b);
    if (!abi.call(low_peel_3.func_080104D4, ret2)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    if (save_r5) {
        rt.r[5] = abi.read32(rt.r[13]);
        rt.r[13] +%= 4;
    }
    abi.popReturn();
}

/// Enable WIN0 `(r0, r1, r2, r3)` region `[0x08018E90..0x08018E9C]` and set blend weights `(0x3F, 0x1F)` (`0x08018E4C`).
pub fn func_08018E4C() callconv(.c) void {
    if (!abi.enter(0x08018E4C)) return;
    abi.fetches(35);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const d = abi.read32(0x08018E90);
    abi.write8(d +% 1, abi.read8(d +% 1) | 0x20);
    const x0 = abi.signExtend16(@truncate(rt.r[0]));
    const y0 = abi.signExtend16(@truncate(rt.r[1]));
    const w = abi.signExtend16(@truncate(rt.r[2]));
    const h = abi.signExtend16(@truncate(rt.r[3]));
    const wh: u16 = @truncate((@as(u32, @bitCast(x0)) << 8) | (@as(u32, @bitCast(x0 +% w))));
    const wv: u16 = @truncate((@as(u32, @bitCast(y0)) << 8) | (@as(u32, @bitCast(y0 +% h))));
    abi.write16(abi.read32(0x08018E94), wh);
    abi.write16(abi.read32(0x08018E98), wv);
    const win_in = abi.read32(0x08018E9C);
    abi.write16(win_in, 0x3F);
    abi.write16(win_in +% 2, 0x1F);

    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Clear HUD cursor `0x08020568`/`0x08019058`, DMA `0x400`-byte tiles, and dispatch `0x080132D8(r0+0x44)` (`0x08019168`).
pub fn func_08019168() callconv(.c) void {
    if (!abi.enter(0x08019168)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    const st = rt.r[0];
    rt.r[4] = st;
    if (!abi.call(syncMapCursorPixelFromTile, 0x08019171)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_08019058, 0x08019175)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0801918C);
    rt.r[1] = abi.read32(0x08019190);
    abi.setRegNz(&rt.r[2], @as(u32, 0x80) << 4);
    if (!dma.enqueueOrCopyAbiCall(0x08019181)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(st +% 0x44);
    if (!abi.call(low_peel_6.func_080132D8, 0x08019187)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reset panel `func_08019168`, clear window `(0, 1, 6, 0xC)`, reset units/cursor, and release turn lock `0x08035230` (`0x080191C4`).
pub fn func_080191C4() callconv(.c) void {
    if (!abi.enter(0x080191C4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(func_08019168, 0x080191CB)) return;

    abi.fetches(8);
    abi.setRegNz(&rt.r[0], 0);
    abi.setRegNz(&rt.r[1], 1);
    abi.setRegNz(&rt.r[2], 6);
    abi.setRegNz(&rt.r[3], 0xC);
    if (!abi.call(ui.func_080198FC, 0x080191D7)) return;

    abi.fetches(4);
    if (!abi.call(refreshViewportTerrainTiles, 0x080191DB)) return;
    abi.fetches(4);
    if (!abi.call(refreshViewportOverlayTiles, 0x080191DF)) return;
    abi.fetches(4);
    if (!abi.call(turn.func_08035230, 0x080191E3)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Reset map display state `[0x0801F0B0..0x0801F0E0]` around `0x0802BF70`, `0x08035240`, `0x08016F0C`, `0x080244FC` (`0x0801F058`).
pub fn func_0801F058() callconv(.c) void {
    if (!abi.enter(0x0801F058)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    rt.r[6] = 0;
    rt.r[4] = 0;
    const p0 = abi.read32(0x0801F0B0);
    abi.write16(p0, 0);
    abi.write16(p0 +% 2, 0);
    const p1 = abi.read32(0x0801F0B4);
    abi.write16(p1, 0);
    abi.write16(p1 +% 2, 0);
    if (!abi.call(ui.initHudPanelState, 0x0801F06F)) return;

    abi.fetches(8);
    abi.write32(abi.read32(0x0801F0B8), 0);
    abi.write32(abi.read32(0x0801F0BC), 0);
    if (!abi.call(state.func_08035240, 0x0801F07B)) return;

    abi.fetches(18);
    abi.write16(abi.read32(0x0801F0C0), 0);
    abi.write16(abi.read32(0x0801F0C4), 0);
    abi.write16(abi.read32(0x0801F0C8), 0);
    abi.write32(abi.read32(0x0801F0CC), 1);
    abi.write16(abi.read32(0x0801F0D0), 0xB);
    abi.write16(abi.read32(0x0801F0D4), 0);
    rt.r[5] = 1;
    if (!abi.call(low_peel_1.func_08016F0C, 0x0801F09B)) return;

    abi.fetches(10);
    abi.write16(abi.read32(0x0801F0D8), 0);
    abi.write16(abi.read32(0x0801F0DC), 1);
    abi.write8(abi.read32(0x0801F0E0), 0);
    if (!abi.call(unit.clearAllUnitSlots, 0x0801F0AB)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Tear down movement/range overlays (`0x08025080`, `0x08024EE8`, `0x08024D58`, `0x080356EC`) (`0x0801F0E4`).
pub fn func_0801F0E4() callconv(.c) void {
    if (!abi.enter(0x0801F0E4)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(unit.resetAllArmyEntities, 0x0801F0EB)) return;
    abi.fetches(4);
    if (!abi.call(unit.initAllArmyEntitiesAndCounts, 0x0801F0EF)) return;
    abi.fetches(4);
    if (!abi.call(turn.advanceActiveArmyAndDay, 0x0801F0F3)) return;
    abi.fetches(4);
    if (!abi.call(turn.initWeatherOverlayForBattle, 0x0801F0F7)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Sync field sprites/camera (`0x0801F4B8`, `0x080251BC`, `0x080689A8`, `0x08068A64`) (`0x0801F0FC`).
pub fn func_0801F0FC() callconv(.c) void {
    if (!abi.enter(0x0801F0FC)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(rebuildMapPropertyLists, 0x0801F103)) return;
    abi.fetches(4);
    if (!abi.call(recountAllArmyProperties, 0x0801F107)) return;
    abi.fetches(4);
    if (!abi.call(ai.computeAiMapTerrainDomainFlags, 0x0801F10B)) return;
    abi.fetches(4);
    if (!abi.call(ai.rebuildAllArmiesAiStrategicRoutes, 0x0801F10F)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Clear map overlays (`0x08011910`, `0x08011804`, `0x08020190`, `0x080220F8`), zero `[0x0802040C]`, focus `[0x08020410]` (`0x080203E8`).
pub fn func_080203E8() callconv(.c) void {
    if (!abi.enter(0x080203E8)) return;
    abi.fetches(5);
    abi.pushLr();
    if (!abi.call(low_peel_3.func_08011910, 0x080203EF)) return;
    abi.fetches(4);
    if (!hw.markDisplayDirtyCall(0x080203F3)) return;
    abi.fetches(4);
    if (!abi.call(refreshViewportOverlayTiles, 0x080203F7)) return;
    abi.fetches(4);
    if (!abi.call(ui.func_080220F8, 0x080203FB)) return;

    abi.fetches(8);
    abi.write8(abi.read32(0x0802040C), 0);
    rt.r[0] = abi.read32(0x08020410);
    if (!proc.killProcByCallbackCall(0x08020407)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Load cursor/map marker graphics and palettes (`[0x080204F0..0x0802050C]`) (`0x080204B4`).
pub fn func_080204B4() callconv(.c) void {
    if (!abi.enter(0x080204B4)) return;
    abi.fetches(7);
    abi.pushLr();
    rt.r[0] = abi.read32(0x080204F0);
    rt.r[1] = abi.read32(0x080204F4);
    if (!dma.copyVramCheckedCall(0x080204BF)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x080204F8);
    abi.setRegNz(&rt.r[1], @as(u32, 0x88) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x080204CB)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x080204FC);
    rt.r[1] = abi.read32(0x08020500);
    if (!dma.copyVramCheckedCall(0x080204D3)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08020504);
    abi.setRegNz(&rt.r[1], @as(u32, 0x80) << 2);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!dma.copyPaletteCall(0x080204DF)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08020508);
    rt.r[1] = abi.read32(0x0802050C);
    abi.setRegNz(&rt.r[2], @as(u32, 0xA0) << 2);
    if (!dma.copyAutoAbiCall(0x080204EB)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Convert active cursor `[0x08020D64]` via `0x08020C0C` and pan camera `0x08020B48` with speed `i16(r0)` (`0x08020D14`).
pub fn func_08020D14() callconv(.c) void {
    if (!abi.enter(0x08020D14)) return;
    abi.fetches(21);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 8;

    const speed: u32 = @bitCast(abi.signExtend16(@truncate(rt.r[0])));
    const cur = abi.read32(0x08020D64);
    const py_ptr = rt.r[13] +% 6;
    const px_ptr = rt.r[13] +% 4;
    rt.r[4] = speed;
    rt.r[5] = py_ptr;
    abi.write32(rt.r[13], py_ptr);
    rt.r[0] = @bitCast(abi.signExtend16(@truncate(@as(u32, abi.read16(cur)) << 4)));
    rt.r[1] = @bitCast(abi.signExtend16(@truncate(@as(u32, abi.read16(cur +% 2)) << 4)));
    rt.r[2] = speed;
    rt.r[3] = px_ptr;
    if (!abi.call(stepCursorPxTowards, 0x08020D3B)) return;

    abi.fetches(18);
    const cam = abi.read32(abi.read32(0x08020D68));
    const sx = abi.read16(px_ptr);
    const cx = abi.read16(cam +% 4);
    const sy = abi.read16(py_ptr);
    const cy = abi.read16(cam +% 6);
    rt.r[5] = sy;
    rt.r[0] = @bitCast(abi.signExtend16(sx -% cx));
    rt.r[1] = @bitCast(abi.signExtend16(sy -% cy));
    rt.r[2] = speed;
    if (!abi.call(drawMapCursorIfMenuInactive, 0x08020D5B)) return;

    abi.fetches(6);
    rt.r[13] +%= 8;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Update tile ownership bits at `(i16 r0, i16 r1)` from `[0x08021B34]` and refresh map layers (`0x08021ADC`).
pub fn func_08021ADC() callconv(.c) void {
    if (!abi.enter(0x08021ADC)) return;
    abi.fetches(31);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const tx = abi.signExtend16(@truncate(rt.r[0]));
    const ty = abi.signExtend16(@truncate(rt.r[1]));
    const map_base = abi.read32(abi.read32(0x08021B28));
    const row_off = abi.read16(map_base +% abi.read32(0x08021B2C) +% @as(u32, @bitCast(ty << 1)));
    const tile_addr = map_base +% abi.read32(0x08021B30) +% @as(u32, @bitCast(@as(i32, row_off) +% tx));
    const old_val = abi.read8(tile_addr) & 0x1F;
    const owner = abi.read8(abi.read32(0x08021B34));
    const new_val: u8 = @truncate(owner +% old_val);
    abi.write8(tile_addr, new_val);
    rt.r[4] = tile_addr;
    rt.r[5] = abi.read8(tile_addr);
    rt.r[0] = @bitCast(tx);
    rt.r[1] = @bitCast(ty);
    abi.setRegNz(&rt.r[2], @as(u32, new_val) & 0xE0);
    if (!abi.call(toggleCapturedPropertyTile, 0x08021B17)) return;

    abi.fetches(4);
    if (!abi.call(unit.func_08021DF8, 0x08021B1B)) return;
    abi.fetches(4);
    if (!abi.call(rebuildMapPropertyLists, 0x08021B1F)) return;
    abi.fetches(4);
    if (!abi.call(recountAllArmyProperties, 0x08021B23)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Configure map PPU BG/blend registers for tactical mode 1 (`0x08021EEC`).
pub fn func_08021EEC() callconv(.c) void {
    if (!abi.enter(0x08021EEC)) return;
    configMapWindowBlendRegs(0x08021F5C, 0x08021F60, 0x08021F64, 0x08021F68, 0x08021F6C, 0x08021F70, 0x08021F74, 0, 2, 1, 0x01, 0x1E, 0, 0x10, true, 27, 0x08021F25, 0x08021F57);
}

/// Configure map PPU BG/blend registers for tactical mode 2 (`0x08022074`).
pub fn func_08022074() callconv(.c) void {
    if (!abi.enter(0x08022074)) return;
    configMapWindowBlendRegs(0x080220DC, 0x080220E0, 0x080220E4, 0x080220E8, 0x080220EC, 0x080220F0, 0x080220F4, 2, 1, 0, 0x01, 0x0C, 0x10, 0x10, false, 23, 0x080220AD, 0x080220D7);
}

/// Configure map PPU BG/blend registers for tactical mode 3 (`0x08022148`).
pub fn func_08022148() callconv(.c) void {
    if (!abi.enter(0x08022148)) return;
    configMapWindowBlendRegs(0x080221B4, 0x080221B8, 0x080221BC, 0x080221C0, 0x080221C4, 0x080221C8, 0x080221CC, 0, 2, 1, 0x02, 0x18, 6, 0x10, false, 24, 0x08022181, 0x080221AD);
}

fn drawMapLayerEntry(
    comptime arg4_ref: u32,
    comptime pal_ref: u32,
    comptime rows_ref: u32,
    comptime ret1: u32,
    comptime ret2: u32,
    comptime ret2_b: ?u32,
    comptime ret3: u32,
    comptime ret4: u32,
) void {
    abi.fetches(19);
    abi.pushLr();
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r9);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], saved_r8);

    const p0 = rt.r[0];
    const bg_id = rt.r[1];
    const tx = rt.r[2];
    const ty = rt.r[3];
    const pal_bank = abi.read32(rt.r[13] +% 0x18);
    abi.write32(abi.read32(arg4_ref), pal_bank);
    rt.r[0] = abi.read32(pal_ref);
    abi.setRegNz(&rt.r[1], (pal_bank << 21) >> 16);
    abi.setRegNz(&rt.r[2], 0x20);
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, ret1)) return;

    if (ret2_b) |r2b| {
        abi.fetches(5);
        rt.r[0] = p0;
        if (!abi.call(hw.func_0801B850, ret2)) return;
        abi.fetches(5);
        rt.r[0] = p0;
        if (!abi.call(hw.func_0801B860, r2b)) return;
    } else {
        abi.fetches(5);
        rt.r[0] = p0;
        if (!abi.call(low_peel_11.func_080391C8, ret2)) return;
    }

    abi.fetches(16);
    const row_base = abi.read32(abi.read32(rows_ref) +% (bg_id << 2));
    rt.r[0] = row_base +% (ty << 6) +% (tx << 1);
    abi.setRegNz(&rt.r[1], pal_bank << 12);
    if (!abi.call(low_peel_8.func_0803942C, ret3)) return;

    abi.fetches(7);
    abi.setRegNz(&rt.r[0], bg_id & 0xFF);
    if (!abi.call(low_peel_1.func_080117EC, ret4)) return;

    abi.fetches(8);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[9] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Draw map layer entry via `0x080391C8` + `0x0803942C` (`0x08039080`).
pub fn func_08039080() callconv(.c) void {
    if (!abi.enter(0x08039080)) return;
    drawMapLayerEntry(0x080390DC, 0x080390E0, 0x080390E4, 0x080390A3, 0x080390A9, null, 0x080390C5, 0x080390CF);
}

/// Draw map layer entry via `0x0801B850`/`0x0801B860` + `0x0803942C` (`0x080390E8`).
pub fn func_080390E8() callconv(.c) void {
    if (!abi.enter(0x080390E8)) return;
    drawMapLayerEntry(0x08039148, 0x0803914C, 0x08039150, 0x0803910B, 0x08039111, 0x08039117, 0x08039133, 0x0803913D);
}

/// Apply map layer palette `0x08022640(u16(r0+0x1E))`, init map viewport/windows, and sync `0x080226A4` (`0x08039730`).
pub fn func_08039730() callconv(.c) void {
    if (!abi.enter(0x08039730)) return;
    abi.fetches(6);
    abi.pushLr();
    rt.r[0] = abi.read16(rt.r[0] +% 0x1E);
    if (!abi.call(openTileInfoScreenOrMapTiles, 0x08039739)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x0803977C);
    if (!abi.call(low_peel_15.func_080392A4, 0x0803973F)) return;

    abi.fetches(4);
    if (!abi.call(low_peel_11.func_080395B4, 0x08039743)) return;

    abi.fetches(28);
    const cam = abi.read32(abi.read32(0x08039784));
    abi.write16(abi.read32(0x08039780), @truncate((@as(u32, abi.read16(cam)) << 1) -% 0xA8));
    abi.write16(abi.read32(0x08039788), @truncate((@as(u32, abi.read16(cam +% 2)) << 1) -% 0x60));
    abi.write8(abi.read32(0x0803978C), 0x5D);
    abi.write8(abi.read32(0x08039790), 0xF0);
    abi.write8(abi.read32(0x08039794), 0);
    abi.write8(abi.read32(0x08039798), 0xA0);
    if (!abi.call(battle.func_080226A4, 0x08039777)) return;

    abi.fetches(4);
    abi.popReturn();
}

/// Clear map overlay flags `[0x0803C954]`, switch to map view mode 2, and update cursor `0x080197D8` (`0x0803C91C`).
pub fn func_0803C91C() callconv(.c) void {
    if (!abi.enter(0x0803C91C)) return;
    abi.fetches(13);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);

    const state_ref = abi.read32(0x0803C954);
    const ui_state = abi.read32(state_ref);
    abi.write8(ui_state +% 9, 0);
    abi.write8(ui_state +% 0xA, 0xFF);
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(func_08020D14, 0x0803C933)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x0803C958);
    abi.setRegNz(&rt.r[1], 0);
    if (!proc.spawnProcCall(0x0803C93B)) return;

    abi.fetches(9);
    const st = abi.read32(state_ref);
    rt.r[0] = abi.read8(st +% 2);
    rt.r[1] = abi.read8(st +% 3);
    abi.setRegNz(&rt.r[2], 0x10);
    abi.setRegNz(&rt.r[3], 0xA);
    if (!abi.call(low_peel_10.func_080197D8, 0x0803C949)) return;

    abi.fetches(5);
    abi.setRegNz(&rt.r[0], 2);
    if (!abi.call(low_peel_1.func_080117EC, 0x0803C94F)) return;

    abi.fetches(5);
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

fn uploadFactionPalettes(
    state_ptr_pool: u32,
    pal_a_pool: u32,
    pal_b_pool: u32,
    pal_c_pool: u32,
    rets: [11]u32,
) bool {
    const state_base = abi.read32(abi.read32(state_ptr_pool));
    const pal_a = abi.read32(pal_a_pool);
    const a_srcs = [_]u32{ 0x82, 0xEA, 0x152, 0x1BA };
    const a_dsts = [_]u32{ 0x180, 0x1A0, 0x1C0, 0x1E0 };
    inline for (0..4) |i| {
        const idx = @as(u32, abi.read8(state_base +% a_srcs[i])) -% 1;
        rt.r[0] = (idx << 5) +% pal_a;
        rt.r[1] = a_dsts[i];
        rt.r[2] = 0x20;
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[i])) return false;
        abi.fetches(if (i < 3) 14 else 12);
    }

    const pal_b = abi.read32(pal_b_pool);
    const b_srcs = [_]u32{ 0x1A, 0x82, 0xEA, 0x152, 0x1BA };
    inline for (0..5) |i| {
        const idx: u32 = abi.read8(state_base +% b_srcs[i]);
        rt.r[0] = (idx << 5) +% pal_b;
        rt.r[1] = 0x300 +% @as(u32, i * 0x20);
        rt.r[2] = 0x20;
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[4 + i])) return false;
        abi.fetches(if (i < 4) 12 else 9);
    }

    rt.r[0] = pal_b +% 0xC0;
    rt.r[1] = 0x3A0;
    rt.r[2] = 0x20;
    if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[9])) return false;

    if (rets[10] != 0) {
        abi.fetches(8);
        rt.r[0] = abi.read32(pal_c_pool);
        rt.r[1] = 0x140;
        rt.r[2] = 0x20;
        if (!abi.call(dma.copyMaskedPaletteAndCommitA, rets[10])) return false;
    }
    return true;
}

fn refreshMapViewAndCursor(view_pool: u32, cursor_pool: u32, rets: [4]u32) bool {
    abi.fetches(7);
    rt.r[0] = abi.read8(abi.read32(view_pool) +% 0x2C);
    if (!abi.call(turn.loadWeatherTilesAndPalette, rets[0])) return false;
    abi.fetches(4);
    if (!abi.call(func_080204B4, rets[1])) return false;
    abi.fetches(6);
    const cursor_ptr = abi.read32(cursor_pool);
    rt.r[4] = cursor_ptr;
    rt.r[0] = abi.read16(cursor_ptr);
    if (!abi.call(func_080199A0, rets[2])) return false;
    abi.fetches(5);
    rt.r[0] = abi.read16(rt.r[4]);
    if (!abi.call(unit.func_08019970, rets[3])) return false;
    return true;
}

/// Reset display state, upload all faction/UI palettes, and refresh map view & cursor (`0x0801CA34`).
pub fn func_0801CA34() callconv(.c) void {
    if (!abi.enter(0x0801CA34)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);

    rt.r[0] = abi.read32(0x0801CB58);
    if (!abi.call(low_peel_3.func_0800FC74, 0x0801CA41)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x0801CB5C);
    if (!abi.call(low_peel_3.func_0800FC74, 0x0801CA47)) return;
    abi.fetches(15);

    if (!uploadFactionPalettes(0x0801CB60, 0x0801CB64, 0x0801CB68, 0x0801CB6C, .{
        0x0801CA61, 0x0801CA79, 0x0801CA93, 0x0801CAA9,
        0x0801CABD, 0x0801CAD1, 0x0801CAE5, 0x0801CAF9, 0x0801CB0D,
        0x0801CB1B, 0x0801CB27,
    })) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x0801CB70);
    rt.r[1] = 0x240;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x0801CB33)) return;

    if (!refreshMapViewAndCursor(0x0801CB74, 0x0801CB78, .{
        0x0801CB3D, 0x0801CB41, 0x0801CB49, 0x0801CB4F,
    })) return;

    abi.fetches(7);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Spawn jittered particle effect around `(i16 r0, i16 r1)` using entry `u8 r2` (`0x08020414`).
pub fn func_08020414() callconv(.c) void {
    if (!abi.enter(0x08020414)) return;
    abi.fetches(27);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[9]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);
    rt.r[13] -%= 0x10;

    const base_x = rt.r[0] & 0xFFFF;
    const base_y = rt.r[1] & 0xFFFF;
    const kind = rt.r[2] & 0xFF;
    abi.write32(rt.r[13] +% 0x8, 0);
    abi.write32(rt.r[13] +% 0xC, 0);
    rt.r[8] = abi.read32(0x080204A8);
    rt.r[0] = abi.read32(abi.read32(0x080204AC));
    rt.r[1] = 7;
    if (!math.divUnsigned32Call(0x08020447)) return;

    abi.fetches(43);
    const scale: u32 = abi.read8((rt.r[0] & 3) +% rt.r[8]);
    const entry = (kind << 3) +% abi.read32(0x080204B0);
    const dx: u32 = @bitCast(abi.signExtend8(abi.read8(entry +% 4)));
    const dy: u32 = @bitCast(abi.signExtend8(abi.read8(entry +% 5)));
    const attr_addr = rt.r[13] +% 0x8;
    abi.write8(attr_addr +% 5, @truncate((@as(u32, abi.read8(attr_addr +% 5)) & 0xF) | 0x10));

    const sx: u32 = @bitCast(abi.signExtend16(@truncate(base_x)));
    const sy: u32 = @bitCast(abi.signExtend16(@truncate(base_y)));
    const out_x = sx +% (scale *% dx);
    const out_y = sy +% (scale *% dy);
    const sprite_desc = abi.read32(entry);
    const attr0 = abi.read32(rt.r[13] +% 0x8);
    const attr1 = abi.read32(rt.r[13] +% 0xC);
    abi.write32(rt.r[13] +% 0x0, attr1);
    abi.write32(rt.r[13] +% 0x4, 0);
    rt.r[0] = out_x;
    rt.r[1] = out_y;
    rt.r[2] = sprite_desc;
    rt.r[3] = attr0;
    if (!abi.call(low_peel_1.func_080157E4, 0x08020499)) return;

    abi.fetches(9);
    rt.r[13] +%= 0x10;
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Full battle-map graphics, tileset, UI, palette, and cursor initialization (`0x08020D6C`).
pub fn func_08020D6C() callconv(.c) void {
    if (!abi.enter(0x08020D6C)) return;
    abi.fetches(8);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[9]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);

    if (!abi.call(clusters_low_2.func_0800FC58, 0x08020D79)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_1.func_0800F1B0, 0x08020D7D)) return;
    abi.fetches(5);
    rt.r[0] = abi.read32(0x08020F78);
    if (!abi.call(low_peel_14.func_08010D00, 0x08020D83)) return;
    abi.fetches(4);
    if (!abi.call(syncCameraScrollRegisters, 0x08020D87)) return;
    abi.fetches(4);
    if (!abi.call(low_peel_6.func_08010974, 0x08020D8B)) return;

    abi.fetches(7);
    const vram_base = abi.read32(0x08020F80);
    rt.r[0] = abi.read32(0x08020F7C);
    rt.r[1] = vram_base;
    if (!dma.copyVramCheckedCall(0x08020D95)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x08020F84);
    rt.r[1] = vram_base +% 0x8000;
    if (!dma.copyVramCheckedCall(0x08020DA3)) return;

    abi.fetches(5);
    rt.r[0] = 0;
    if (!abi.call(low_peel_1.func_08012830, 0x08020DA9)) return;

    abi.fetches(8);
    rt.r[4] = abi.read32(0x08020F88);
    rt.r[0] = rt.r[4];
    rt.r[1] = abi.read32(0x08020F8C);
    rt.r[2] = 0xA0;
    if (!dma.copyAutoAbiCall(0x08020DB5)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08020F90);
    rt.r[1] = abi.read32(0x08020F94);
    rt.r[2] = 0xC00;
    if (!dma.copyAutoAbiCall(0x08020DC1)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08020F98);
    rt.r[1] = abi.read32(0x08020F9C);
    rt.r[2] = 0x200;
    if (!dma.copyAutoAbiCall(0x08020DCD)) return;

    abi.fetches(6);
    rt.r[0] = abi.read32(0x08020FA0);
    rt.r[1] = abi.read32(0x08020FA4);
    if (!dma.copyVramCheckedCall(0x08020DD5)) return;

    abi.fetches(9);
    rt.r[0] = abi.read32(0x08020FA8);
    rt.r[1] = abi.read32(0x08020FAC);
    rt.r[2] = 0x180;
    if (!dma.copyAutoAbiCall(0x08020DE3)) return;

    abi.fetches(8);
    rt.r[0] = rt.r[4] +% 0xA0;
    rt.r[1] = abi.read32(0x08020FB0);
    rt.r[2] = 0x20;
    if (!dma.copyAutoAbiCall(0x08020DEF)) return;

    const dma_0800: [3][3]u32 = .{
        .{ 0x08020FB4, 0x08020FB8, 0x08020DFD },
        .{ 0x08020FBC, 0x08020FC0, 0x08020E07 },
        .{ 0x08020FC4, 0x08020FC8, 0x08020E11 },
    };
    inline for (dma_0800, 0..) |d, i| {
        abi.fetches(if (i == 0) 9 else 7);
        rt.r[0] = abi.read32(d[0]);
        rt.r[1] = abi.read32(d[1]);
        rt.r[2] = 0x800;
        if (!abi.call(dma.copyAutoAbi, d[2])) return;
    }

    abi.fetches(14);
    if (!uploadFactionPalettes(0x08020FCC, 0x08020FD0, 0x08020FD4, 0x08020FD8, .{
        0x08020E29, 0x08020E3F, 0x08020E59, 0x08020E6F,
        0x08020E83, 0x08020E97, 0x08020EAB, 0x08020EBF, 0x08020ED3,
        0x08020EE1, 0,
    })) return;

    abi.fetches(4);
    if (!abi.call(battle.loadBattleMenuActionIcons, 0x08020EE5)) return;
    abi.fetches(8);
    rt.r[0] = abi.read32(0x08020FD8);
    rt.r[1] = 0x140;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08020EF1)) return;

    const obj_dmas: [3][4]u32 = .{
        .{ 0x08020FDC, 0x08020FE0, 0x800, 0x08020EFB },
        .{ 0x08020FE4, 0x08020FE8, 0x160, 0x08020F07 },
        .{ 0x08020FEC, 0x08020FF0, 0x6C0, 0x08020F13 },
    };
    inline for (obj_dmas, 0..) |d, i| {
        abi.fetches(if (i == 0) 7 else 8);
        rt.r[0] = abi.read32(d[0]);
        rt.r[1] = abi.read32(d[1]);
        rt.r[2] = d[2];
        if (!abi.call(dma.copyAutoAbi, d[3])) return;
    }

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08020FF4);
    rt.r[1] = 0x240;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08020F1F)) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x08020FF8);
    rt.r[1] = 0x2A0;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x08020F2B)) return;

    abi.fetches(5);
    rt.r[0] = abi.read32(0x08020FFC);
    if (!abi.call(func_08038C70, 0x08020F31)) return;
    abi.fetches(4);
    if (!abi.call(unit.func_08021DF8, 0x08020F35)) return;
    abi.fetches(4);
    if (!abi.call(func_080203E8, 0x08020F39)) return;

    abi.fetches(7);
    rt.r[0] = abi.read32(0x08021000);
    rt.r[1] = abi.read32(0x08021004);
    rt.r[2] = 0x800;
    if (!dma.copyAutoAbiCall(0x08020F43)) return;
    abi.fetches(4);
    if (!abi.call(clusters_low_2.func_08036464, 0x08020F47)) return;
    abi.fetches(4);
    if (!abi.call(dma.copyBgTilemapBlockA, 0x08020F4B)) return;
    abi.fetches(4);
    if (!abi.call(turn.func_080357C8, 0x08020F4F)) return;

    if (!refreshMapViewAndCursor(0x08021008, 0x0802100C, .{
        0x08020F59, 0x08020F5D, 0x08020F65, 0x08020F6B,
    })) return;

    abi.fetches(8);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[9] = rt.r[4];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Reload faction/UI palettes and refresh map view & cursor (`0x080226B8`).
pub fn func_080226B8() callconv(.c) void {
    if (!abi.enter(0x080226B8)) return;
    abi.fetches(18);
    abi.pushLr();
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[6]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[5]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[4]);
    rt.r[13] -%= 4;
    abi.write32(rt.r[13], rt.r[8]);

    if (!uploadFactionPalettes(0x080227D0, 0x080227D4, 0x080227D8, 0x080227DC, .{
        0x080226D9, 0x080226F1, 0x0802270B, 0x08022721,
        0x08022735, 0x08022749, 0x0802275D, 0x08022771, 0x08022785,
        0x08022793, 0x0802279F,
    })) return;

    abi.fetches(8);
    rt.r[0] = abi.read32(0x080227E0);
    rt.r[1] = 0x240;
    rt.r[2] = 0x20;
    if (!dma.copyPaletteCall(0x080227AB)) return;

    if (!refreshMapViewAndCursor(0x080227E4, 0x080227E8, .{
        0x080227B5, 0x080227B9, 0x080227C1, 0x080227C7,
    })) return;

    abi.fetches(7);
    rt.r[3] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[8] = rt.r[3];
    rt.r[4] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[5] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    rt.r[6] = abi.read32(rt.r[13]);
    rt.r[13] +%= 4;
    abi.popReturn();
}

/// Copy 3KB map graphics chunk (`slot * 0xC00`) to `*[0x0801F818]` from active layer bank (`0x0801F7EC`).
pub fn func_0801F7EC() callconv(.c) void {
    if (!abi.enter(0x0801F7EC)) return;
    abi.fetches(4);
    abi.pushLr();
    const slot = abi.arg(0) & 0xFF;
    abi.fetches(10);
    const dst = slot *% 0xC00 +% abi.read32(0x0801F818);
    const bank_bits = abi.read32(abi.read32(0x0801F81C));
    abi.fetches(4);
    const bank = (bank_bits << 28) >> 30;
    abi.fetches(10);
    const src = (bank << 14) +% abi.read32(0x0801F820);
    rt.r[0] = dst;
    rt.r[1] = src;
    rt.r[2] = 0xC00;
    rt.r[3] = dst;
    rt.updateNz(rt.r[2]);
    if (!dma.copyAutoAbiCall(0x0801F815)) return;
    abi.fetches(4);
    abi.popReturn();
}

/// Native Zig helper writing terrain ID (`& terrain_id_mask`) when `val >= 0`.
pub fn setMapTerrainTileNative(x: u32, y: u32, val: i32) void {
    if (val < 0) return;
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const dst = types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, row +% x);
    mem.writeU16(dst, @as(u16, @truncate(@as(u32, @bitCast(val)))) & types.MapWorkspace.terrain_id_mask);
}

/// Native Zig helper returning whether a unit occupies `addr.unit_move_target`.
pub fn isMoveTargetTileOccupiedNative() bool {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    return mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, tx +% row)) != 0;
}

/// Write `r2 & terrain_id_mask` into the map terrain tile layer at `(r0, r1)` when `@as(i32, r2) >= 0` (`0x08000D68`).
pub fn setMapTerrainTile() callconv(.c) void {
    if (!abi.enter(0x08000D68)) return;
    if (comptime hal.config.is_native) {
        setMapTerrainTileNative(rt.r[0], rt.r[1], @bitCast(rt.r[2]));
        abi.retLr();
        return;
    }
    abi.fetches(8);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const x = rt.r[0];
    const y = rt.r[1];
    const val = rt.r[2];
    rt.r[5] = x;
    rt.r[4] = y;
    rt.r[3] = val;
    rt.cpuSub(null, val, 0, true);
    if (rt.CPU_N == rt.CPU_V) {
        abi.fetches(18);
        const ws = mem.readU32(types.addr.camera_state_ptr);
        const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
        const cell = row +% x;
        const dst = types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell);
        const masked = val & types.MapWorkspace.terrain_id_mask;
        mem.writeU16(dst, @truncate(masked));
        rt.r[0] = types.MapWorkspace.terrain_id_mask;
        rt.r[1] = dst;
        rt.r[2] = ws;
        rt.cpuAdd(&rt.r[3], masked, 0, false);
        rt.updateNz(masked);
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Write fog/overlay byte `u8(r2)` into `fog_overlay_layer_off` at `(r0, r1)` and notify `0x080087A4` on `7` (`0x08000E04`).
pub fn setMapFogOverlayByte() callconv(.c) void {
    if (!abi.enter(0x08000E04)) return;
    abi.fetches(19);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const x = rt.r[0];
    const y = rt.r[1];
    const val = rt.r[2];
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const cell = row +% x;
    const dst = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell);
    mem.writeU8(dst, @truncate(val));
    rt.r[4] = x;
    rt.r[5] = y;
    rt.r[6] = types.MapWorkspace.row_table_off;
    rt.r[0] = cell;
    rt.r[1] = dst;
    rt.r[3] = types.MapWorkspace.fog_overlay_layer_off;
    rt.cpuSub(null, val, 0x7, true);
    if (rt.CPU_Z) {
        abi.fetches(6);
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(low_peel_6.func_080087A4, 0x08000E2F)) return;
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Return `1` in `r0` if map tile `(r0, r1)` is clear of fog/obscuring overlays (`0x080011E4`).
pub fn isMapTileFogClear() callconv(.c) void {
    if (!abi.enter(0x080011E4)) return;
    abi.fetches(19);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const x = rt.r[0];
    const y = rt.r[1];
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const overlay = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, row +% x));
    var hidden_flag: u32 = 0;
    if (overlay == 2) {
        abi.fetches(6);
        rt.r[0] = x;
        rt.r[1] = y;
        if (!abi.call(low_peel_6.func_080090B4, 0x0800120F)) return;
        abi.fetches(4);
        hidden_flag = rt.r[0];
    } else {
        abi.fetches(3);
    }
    abi.fetches(6);
    rt.r[0] = x;
    rt.r[1] = y;
    if (!abi.call(low_peel_3.func_08008818, 0x0800122B)) return;
    abi.fetches(5);
    const sight_block = rt.r[0];
    var clear: u32 = 0;
    rt.cpuSub(null, overlay, 0x7, true);
    if (overlay != 0x7) {
        abi.fetches(4);
        rt.cpuSub(null, overlay, 0xD, true);
        if (overlay != 0xD) {
            abi.fetches(4);
            rt.cpuSub(null, overlay, 0x13, true);
            if (overlay != 0x13) {
                abi.fetches(4);
                rt.cpuSub(null, sight_block, 0, true);
                if (sight_block == 0) {
                    abi.fetches(4);
                    rt.cpuSub(null, hidden_flag, 0, true);
                    if (hidden_flag == 0) {
                        abi.fetches(3);
                        clear = 1;
                    }
                }
            }
        }
    }
    abi.fetches(6);
    abi.setRegNz(&rt.r[0], clear);
    rt.r[1] = clear;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` in `r0` if a unit occupies `addr.unit_move_target`, else `0` (`0x0802DA30`).
pub fn isMoveTargetTileOccupied() callconv(.c) void {
    if (!abi.enter(0x0802DA30)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = @intFromBool(isMoveTargetTileOccupiedNative());
        abi.retLr();
        return;
    }
    abi.fetches(19);
    abi.pushLr();
    abi.pushReg(4);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const tx = mem.readU16(types.addr.unit_move_target);
    const ty = mem.readU16(types.addr.unit_move_target +% 2);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const cell = tx +% row;
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    rt.r[3] = types.addr.unit_move_target;
    rt.r[4] = types.MapWorkspace.row_table_off;
    rt.r[2] = @as(u32, ty) << 1;
    rt.r[1] = ws +% types.MapWorkspace.unit_layer_off +% cell;
    rt.cpuSub(null, occ, 0, true);
    const res: u32 = if (occ == 0) 0 else 1;
    abi.fetches(if (occ == 0) 3 else 4);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

fn forEachViewportTile(
    comptime tile_fn: *const fn () callconv(.c) void,
    comptime tile_ret: u32,
    comptime dirty_fn: *const fn () callconv(.c) void,
    comptime dirty_ret: u32,
) void {
    abi.fetches(4);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    var ty: u32 = 0;
    while (ty < types.MapWorkspace.viewport_tiles) : (ty += 1) {
        abi.fetches(4);
        var tx: u32 = 0;
        while (tx < types.MapWorkspace.viewport_tiles) : (tx += 1) {
            abi.fetches(18);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 4)));
            const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 6)));
            const map_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, @intCast(tx)) +% ox)));
            const map_y: u16 = @truncate(@as(u32, @bitCast(@as(i32, @intCast(ty)) +% oy)));
            rt.r[0] = map_x;
            rt.r[1] = map_y;
            if (!abi.call(tile_fn, tile_ret)) return;
            abi.fetches(7);
        }
        abi.fetches(6);
    }
    abi.fetches(4);
    if (!abi.call(dirty_fn, dirty_ret)) return;
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Redraw all 16x16 visible viewport terrain tiles and mark BG dirty (`0x0801FF70`).
pub fn refreshViewportTerrainTiles() callconv(.c) void {
    if (!abi.enter(0x0801FF70)) return;
    forEachViewportTile(drawMapUnitAtTile, 0x0801FF99, low_peel_1.func_08011814, 0x0801FFAF);
}

/// Redraw all 16x16 visible viewport overlay tiles and trigger overlay refresh (`0x08020190`).
pub fn refreshViewportOverlayTiles() callconv(.c) void {
    if (!abi.enter(0x08020190)) return;
    forEachViewportTile(drawViewportOverlayTile, 0x080201B9, low_peel_1.func_08011824, 0x080201CF);
}


/// Initialize `dst_buf` fog visibility layer (`1` visible, `0` hidden in forest/reef unless occupied by an air unit).
pub fn initFogVisibilityLayerNative(dst_buf: u32) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    const unit_list = mem.readU32(types.addr.unit_list_ptr);
    const unit_stride: u32 = @intCast(types.unit_record_stride);
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell_idx: u32 = @bitCast(row_off +% x);
            const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell_idx) & 0x1F;
            var visible: u8 = 1;
            if (types.isFogHidingTerrain(terrain)) {
                const occ = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell_idx);
                if (occ == 0) {
                    visible = 0;
                } else {
                    const utype = mem.readU8(unit_list +% @as(u32, occ) *% unit_stride);
                    if (!types.isAirUnitType(utype)) visible = 0;
                }
            }
            mem.writeU8(dst_buf +% cell_idx, visible);
        }
    }
}

/// Populate `MapWorkspace.row_table_off[y] = y * width` for `0..height`.
pub fn buildMapRowOffsetTableNative() void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width = mem.readU16(ws);
    const height = mem.readU16(ws +% 2);
    var y: u32 = 0;
    while (y < height) {
        mem.writeU16(types.MapWorkspace.rowEntryAddr(ws, y), @truncate(width *% y));
        y = (y +% 1) & 0xFF;
    }
}

/// Initialize fog visibility byte layer `r0` (`0x0801DF34`).
pub fn initFogVisibilityLayer() callconv(.c) void {
    if (!abi.enter(0x0801DF34)) return;
    if (comptime hal.config.is_native) {
        initFogVisibilityLayerNative(rt.r[0]);
        abi.retLr();
        return;
    }
    abi.fetches(15);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const saved_r9 = rt.r[9];
    const saved_r10 = rt.r[10];
    const dst_buf = rt.r[0];
    const ws0 = mem.readU32(types.addr.camera_state_ptr);
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws0 +% 2)));
    var y: i32 = 0;
    var x: i32 = 0;
    if (height <= 0) {
        rt.r[1] = types.addr.camera_state_ptr;
        rt.r[2] = @bitCast(height);
        rt.cpuSub(null, 0, @bitCast(height), true);
    } else {
        abi.fetches(3);
        while (y < height) : (y += 1) {
            abi.fetches(9);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
            if (width > 0) {
                abi.fetches(16);
                x = 0;
                while (x < width) : (x += 1) {
                    abi.fetches(15);
                    const ws_cur = mem.readU32(types.addr.camera_state_ptr);
                    const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(y)))));
                    const cell_idx: u32 = @bitCast(row_off +% x);
                    const terrain = mem.readU8(ws_cur +% types.MapWorkspace.fog_overlay_layer_off +% cell_idx) & 0x1F;
                    if (!types.isFogHidingTerrain(terrain)) {
                        abi.fetches(9);
                        mem.writeU8(dst_buf +% cell_idx, 1);
                    } else {
                        abi.fetches(6);
                        const occ = mem.readU8(ws_cur +% types.MapWorkspace.unit_occupancy_layer_off +% cell_idx);
                        var visible: u8 = 0;
                        if (occ != 0) {
                            abi.fetches(15);
                            const unit_list = mem.readU32(types.addr.unit_list_ptr);
                            const utype = mem.readU8(unit_list +% @as(u32, occ) *% @as(u32, types.unit_record_stride));
                            if (types.isAirUnitType(utype)) {
                                abi.fetches(6);
                                visible = 1;
                            } else {
                                abi.fetches(13);
                            }
                        } else {
                            abi.fetches(13);
                        }
                        mem.writeU8(dst_buf +% cell_idx, visible);
                    }
                    abi.fetches(12);
                }
            }
            abi.fetches(12);
        }
        rt.r[1] = @bitCast(y);
        rt.r[2] = types.addr.camera_state_ptr;
        rt.r[12] = @as(u32, @bitCast(y - 1)) << 16;
        rt.cpuSub(null, @bitCast(y), @bitCast(height), true);
    }
    abi.fetches(10);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

/// Populate `MapWorkspace.row_table_off` row byte offsets (`0x0801F140`).
pub fn buildMapRowOffsetTable() callconv(.c) void {
    if (!abi.enter(0x0801F140)) return;
    if (comptime hal.config.is_native) {
        buildMapRowOffsetTableNative();
        abi.retLr();
        return;
    }
    abi.fetches(9);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const ws0 = mem.readU32(types.addr.camera_state_ptr);
    const h0 = mem.readU16(ws0 +% 2);
    if (h0 == 0) {
        rt.r[2] = types.addr.camera_state_ptr;
        rt.r[3] = 0;
        rt.cpuSub(null, 0, 0, true);
    } else {
        abi.fetches(4);
        var y: u32 = 0;
        var last_row: u32 = 0;
        var last_h: u32 = h0;
        while (true) {
            abi.fetches(16);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            const width = mem.readU16(ws);
            last_row = width *% y;
            mem.writeU16(types.MapWorkspace.rowEntryAddr(ws, y), @truncate(last_row));
            y = (y +% 1) & 0xFF;
            last_h = mem.readU16(ws +% 2);
            if (y >= last_h) break;
        }
        rt.r[1] = last_row;
        rt.r[2] = last_h;
        rt.r[3] = y;
        rt.cpuSub(null, y, last_h, true);
    }
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    const lr_val = abi.popReg();
    rt.r[0] = lr_val;
    rt.r[15] = lr_val;
    rt.recompReturn(lr_val);
}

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

/// Return income per turn for property `terrain_id`, or `0` for non-income terrain (`0x08025138`).
pub fn getPropertyIncomeValueNative(terrain_id: u8) u32 {
    return switch (terrain_id) {
        6, 8, 10, 11, 14, 17, 18 => mem.readU32(types.addr.battle_ui_state +% types.BattleUiState.funds_per_property_off),
        else => 0,
    };
}

/// Recompute every army's property counts, daily income, and HQ tile coordinates from the map (`0x080251BC`).
pub fn recountAllArmyPropertiesNative() void {
    const entity_base = mem.entityTableBase();
    for (0..5) |army| {
        const e = mem.entitySlotAddr(entity_base, army);
        mem.writeU32(e +% @offsetOf(types.UnitEntity, "daily_income"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "port_count"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "city_count"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "base_count"), 0);
        mem.writeU8(e +% @offsetOf(types.UnitEntity, "airport_count"), 0);
        const hqx_addr = e +% @offsetOf(types.UnitEntity, "hq_x");
        mem.writeU8(hqx_addr, mem.readU8(hqx_addr) | 0x80);
    }

    const map_base = mem.cameraStateAddr();
    const width: u32 = mem.readU16(map_base);
    const height: u32 = mem.readU16(map_base +% 2);
    var y: u32 = 0;
    while (y < height) : (y += 1) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(map_base, y));
        var x: u32 = 0;
        while (x < width) : (x += 1) {
            const tile = mem.readU8(
                types.MapWorkspace.tileAddrU8(map_base, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row_off) +% x),
            );
            const owner = tile >> 5;
            if (owner == 0) continue;
            const tid = tile & 0x1F;
            const e = mem.entitySlotAddr(entity_base, owner);
            switch (tid) {
                6, 8, 10, 11, 14 => {
                    const inc_addr = e +% @offsetOf(types.UnitEntity, "daily_income");
                    mem.writeU32(inc_addr, mem.readU32(inc_addr) +% getPropertyIncomeValueNative(tid));
                    switch (tid) {
                        8 => {
                            mem.writeU8(e +% @offsetOf(types.UnitEntity, "hq_x"), @truncate(x));
                            mem.writeU8(e +% @offsetOf(types.UnitEntity, "hq_y"), @truncate(y));
                        },
                        14 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "port_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        6 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "city_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        10 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "base_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        11 => {
                            const cnt = e +% @offsetOf(types.UnitEntity, "airport_count");
                            mem.writeU8(cnt, mem.readU8(cnt) +% 1);
                        },
                        else => unreachable,
                    }
                },
                else => {},
            }
        }
    }
}

/// Grant start-of-turn property income (plus CO daily/day-1 bonus) to the active army (`0x08025310`).
pub fn grantActiveArmyTurnIncomeNative() void {
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const base_income = mem.readU32(
        mem.entitySlotAddr(mem.entityTableBase(), active_army) +% @offsetOf(types.UnitEntity, "daily_income"),
    );
    const off = co.armyCoTableOffsetNative(active_army);
    const co_entry = types.addr.co_data_table +% off.co_off +% off.active_off;
    const daily_bonus: i32 = mem.readI16(co_entry +% types.CoPower.daily_income_bonus_off);
    const day1_bonus: i32 = if (mem.readU16(types.addr.day_counter) == 1)
        mem.readI16(co_entry +% types.CoPower.day1_income_bonus_off)
    else
        0;
    const total = base_income +% @as(u32, @bitCast(day1_bonus)) +% @as(u32, @bitCast(daily_bonus));
    unit.addArmyFundsNative(active_army, total);
}

/// Return per-turn income value for property `u8(r0)` (`0x08025138`).
pub fn getPropertyIncomeValue() callconv(.c) void {
    if (!abi.enter(0x08025138)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getPropertyIncomeValueNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802514C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x08025184 => continue :blk 3,
                0x08025190 => continue :blk 2,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        2 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0802518C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x28);
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]); return;
        },
        else => unreachable,
    }
}

/// Recount all armies' properties, daily income, and HQ coords (`0x080251BC`).
pub fn recountAllArmyProperties() callconv(.c) void {
    if (!abi.enter(0x080251BC)) return;
    if (comptime hal.config.is_native) {
        recountAllArmyPropertiesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08025200);
            rt.r[12] = rt.r[0];
            rt.r[4] = abi.read32(0x08025204);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(26);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write32(rt.r[0] +% 0x8, rt.r[3]);
            abi.write8(rt.r[0] +% 0xC, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0xD, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0xE, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0xF, @truncate(rt.r[3]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x29, true);
            abi.setRegNz(&rt.r[0], 0x80);
            rt.r[6] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[6]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.r[1] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(3);
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[6], 0x1, true);
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[3] = abi.read32(0x08025250);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x08025254);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xE0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[6], rt.r[7], 0x0, true);
            continue :blk 3;
        },
        10 => {
            abi.fetches(13);
            rt.r[2] = abi.read32(0x08025258);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 29);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[2], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[3]);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 11;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[1] = abi.read32(0x0802530C);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[12] = rt.r[1];
            continue :blk 7;
        },
        12 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0802525C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080252B0 => continue :blk 15,
                0x080252EA => continue :blk 11,
                0x08025284 => continue :blk 13,
                0x080252C4 => continue :blk 16,
                0x080252D8 => continue :blk 17,
                0x0802529C => continue :blk 14,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1); return;
        },
        13 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x0802528B)) return;
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252A3)) return;
            continue :blk 19;
        },
        15 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252B7)) return;
            continue :blk 20;
        },
        16 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252CB)) return;
            continue :blk 21;
        },
        17 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(getPropertyIncomeValue, 0x080252DF)) return;
            continue :blk 22;
        },
        18 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x29, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[6]));
            continue :blk 11;
        },
        19 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xC);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            continue :blk 11;
        },
        20 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xD, @truncate(rt.r[0]));
            continue :blk 11;
        },
        21 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xE);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            continue :blk 11;
        },
        22 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[4] +% 0x8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write32(rt.r[4] +% 0x8, rt.r[1]);
            rt.r[0] = abi.read8(rt.r[4] +% 0xF);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[4] +% 0xF, @truncate(rt.r[0]));
            continue :blk 11;
        },
        else => unreachable,
    }
}

/// Grant active army start-of-turn property & CO income (`0x08025310`).
pub fn grantActiveArmyTurnIncome() callconv(.c) void {
    if (!abi.enter(0x08025310)) return;
    if (comptime hal.config.is_native) {
        grantActiveArmyTurnIncomeNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(29);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[3] = abi.read32(0x08025358);
            rt.r[0] = abi.read16(rt.r[3] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[2] = abi.read32(0x0802535C);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[4] = rt.r[12];
            abi.setRegNz(&rt.r[4], rt.r[4] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read32(rt.r[4] +% 0x8);
            rt.r[6] = abi.read32(0x08025360);
            rt.r[0] = abi.read8(rt.r[4] +% 0x1E);
            abi.setRegNz(&rt.r[5], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x08025364);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[2];
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            rt.r[10] = rt.r[0];
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[1], true);
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[4] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            continue :blk 3;
        },
        3 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x28);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[4]));
            rt.r[0] = abi.read32(0x080253A8);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.r[5] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = rt.r[8];
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[5] << 7);
            rt.r[5] = rt.r[10];
            rt.r[0] = abi.read8(rt.r[5] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[3], true);
            continue :blk 8;
        },
        6 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 9;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 9;
        },
        8 => {
            abi.fetches(5);
            rt.r[0] = rt.r[12];
            if (!abi.call(unit.addArmyFunds, 0x080253C7)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x26);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            continue :blk 8;
        },
        10 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0]; rt.recompReturn(rt.r[0]); return;
        },
        else => unreachable,
    }
}

/// Recompute primary/secondary Fog-of-War viewer masks (`UnitEntity.flags_1c`) and layer indices (`0x0801E188`).
pub fn updateArmyFogViewerMasksNative() void {
    const base = mem.entityTableBase();
    var idx: u16 = 0;
    while (idx <= 4) : (idx += 1) {
        mem.writeU8(mem.entitySlotAddr(base, idx) +% @offsetOf(types.UnitEntity, "flags_1c"), 0);
    }

    const active = mem.readU16(types.addr.active_cursor_state);
    const active_ent = mem.entitySlotAddr(base, active);
    const ctrl = mem.readU8(active_ent +% @offsetOf(types.UnitEntity, "controller_type"));
    var mask: u16 = mem.readU16(types.addr.controller_fog_mask_table +% @as(u32, ctrl) *% 2);
    if (mask == 1 and unit.hasOtherHumanTeammateNative(active) != 0) {
        mask = 3;
    }
    mem.writeU8(active_ent +% @offsetOf(types.UnitEntity, "flags_1c"), @truncate(mask));

    var d: u16 = 1;
    while (d <= 3) : (d += 1) {
        var other = active +% d;
        if (other > 4) other -%= 4;
        if (unit.getArmyTeamRelationNative(active, other) == 2) {
            mem.writeU8(mem.entitySlotAddr(base, other) +% @offsetOf(types.UnitEntity, "flags_1c"), @truncate(mask));
        }
    }

    if (unit.hasMultipleHostileHumanTeamsNative(active) == 0) {
        const inv_mask: u8 = @truncate(mask ^ 3);
        var od: u16 = 1;
        while (od <= 3) : (od += 1) {
            var other = active +% od;
            if (other > 4) other -%= 4;
            if (unit.getArmyTeamRelationNative(active, other) == 1) {
                const other_ent = mem.entitySlotAddr(base, other);
                if (mem.readU8(other_ent +% @offsetOf(types.UnitEntity, "controller_type")) == 1) {
                    mem.writeU8(other_ent +% @offsetOf(types.UnitEntity, "flags_1c"), inv_mask);
                    var kd: u16 = 1;
                    while (kd <= 3) : (kd += 1) {
                        var ally = other +% kd;
                        if (ally > 4) ally -%= 4;
                        if (unit.getArmyTeamRelationNative(other, ally) == 2) {
                            mem.writeU8(mem.entitySlotAddr(base, ally) +% @offsetOf(types.UnitEntity, "flags_1c"), inv_mask);
                        }
                    }
                }
            }
        }
    }

    var need_secondary_fallback = true;
    var a: u16 = 1;
    while (a <= 4) : (a += 1) {
        if (unit.isArmyAliveNative(@truncate(a)) != 0) {
            const ent = mem.entitySlotAddr(base, a);
            if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 1 or
                (mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0)
            {
                need_secondary_fallback = false;
                break;
            }
        }
    }
    if (need_secondary_fallback) {
        const cur = mem.readU8(active_ent +% @offsetOf(types.UnitEntity, "flags_1c"));
        mem.writeU8(active_ent +% @offsetOf(types.UnitEntity, "flags_1c"), cur | 2);
    }

    mem.writeU16(types.addr.fog_layer_primary_idx, 0);
    mem.writeU16(types.addr.fog_layer_secondary_idx, 1);
}

/// Recompute Fog-of-War viewer masks and layer indices (`0x0801E188`).
pub fn updateArmyFogViewerMasks() callconv(.c) void {
    if (!abi.enter(0x0801E188)) return;
    if (comptime hal.config.is_native) {
        updateArmyFogViewerMasksNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.r[2] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[6] = abi.read32(0x0801E298);
            abi.setRegNz(&rt.r[5], 0x68);
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[5]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        2 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0801E29C);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[7] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[7], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(unit.hasOtherHumanTeammate, 0x0801E1D9)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0801E29C);
            rt.r[0] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[7]));
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[10] = rt.r[2];
            continue :blk 6;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(7);
            rt.r[1] = rt.r[10];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x3);
            continue :blk 4;
        },
        8 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 9;
        },
        9 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[6] = abi.read32(0x0801E29C);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(unit.getArmyTeamRelation, 0x0801E211)) return;
            continue :blk 10;
        },
        10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        11 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[7]));
            continue :blk 12;
        },
        12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[10] = rt.r[6];
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            if (!abi.call(unit.hasMultipleHostileHumanTeams, 0x0801E237)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[3], 0x68);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[7], rt.r[7] ^ rt.r[0]);
            rt.r[8] = rt.r[7];
            continue :blk 17;
        },
        16 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[4], 0x1);
            rt.r[6] = abi.read32(0x0801E304);
            abi.setRegNz(&rt.r[7], 0x68);
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801E29C);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        19 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x4, true);
            continue :blk 20;
        },
        20 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!abi.call(unit.getArmyTeamRelation, 0x0801E265)) return;
            continue :blk 23;
        },
        21 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x0801E308);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x1C, @truncate(rt.r[0]));
            continue :blk 24;
        },
        22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(unit.isArmyAlive, 0x0801E317)) return;
            continue :blk 25;
        },
        23 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[9] = rt.r[4];
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0801E370);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x0801E374);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        26 => {
            abi.fetches(10);
            rt.r[2] = abi.read32(0x0801E294);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 30;
        },
        27 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        28 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[7]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(unit.isArmyAlive, 0x0801E331)) return;
            continue :blk 31;
        },
        30 => {
            abi.fetches(6);
            rt.r[1] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x1);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            continue :blk 32;
        },
        31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[5], rt.r[6], true);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        33 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[7]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 24;
        },
        35 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            continue :blk 37;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 37;
        },
        37 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            if (!abi.call(unit.getArmyTeamRelation, 0x0801E2AF)) return;
            continue :blk 38;
        },
        38 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[3] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },
        39 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 42;
            }
            continue :blk 41;
        },
        40 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[6], 0x3, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 32;
            }
            continue :blk 27;
        },
        41 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[3]);
            continue :blk 43;
        },
        42 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[3]);
            continue :blk 43;
        },
        43 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = rt.r[8];
            abi.write8(rt.r[0] +% 0x1C, @truncate(rt.r[2]));
            continue :blk 40;
        },
        else => unreachable,
    }
}

/// Mark Manhattan diamond at `(cx, cy)` radius `radius` with `val` on reachability grid where `fog_visibility == 0` (`0x0801E378`).
pub fn markFogShroudedDiamondOnReachGridNative(cx: i16, cy: i16, radius: i16, val: u8) void {
    const y_start: i16 = cy -% radius;
    const y_end: i32 = @as(i32, cy) + @as(i32, radius);
    if (@as(i32, y_start) > y_end) return;

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));

    var y: i16 = y_start;
    var dy: i16 = -%radius;
    while (@as(i32, y) <= y_end) : ({
        y +%= 1;
        dy +%= 1;
    }) {
        if (y < 0 or y >= height) continue;
        const abs_dy: i32 = if (dy < 0) -@as(i32, dy) else @as(i32, dy);
        const x_start: i16 = @truncate(@as(i32, cx) - @as(i32, radius) + abs_dy);
        const x_end: i32 = @as(i32, cx) + @as(i32, radius) - abs_dy;
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));
        const reach_row = mem.reachabilityRowPtr(@intCast(@as(i32, y)));
        var x: i16 = x_start;
        while (@as(i32, x) <= x_end) : (x +%= 1) {
            if (x < 0 or x >= width) continue;
            const cell: u32 = @bitCast(row_off +% @as(i32, x));
            if (mem.readU8(ws +% types.MapWorkspace.fog_visibility_layer_off +% cell) == 0) {
                mem.writeU8(reach_row +% @as(u32, @intCast(@as(i32, x))), val);
            }
        }
    }
}

/// Fill fog-shrouded Manhattan diamond on reachability grid (`0x0801E378`).
pub fn markFogShroudedDiamondOnReachGrid() callconv(.c) void {
    if (!abi.enter(0x0801E378)) return;
    if (comptime hal.config.is_native) {
        markFogShroudedDiamondOnReachGridNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(33);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[5], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], 0, rt.r[5], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            continue :blk 3;
        },
        3 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[7], rt.r[7] << 16);
            rt.r[8] = rt.r[7];
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0801E3FC);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(18);
            rt.r[7] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            rt.r[7] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(&rt.r[2], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 9;
        },
        9 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[2] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 5;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.r[7] = abi.read32(0x0801E490);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 9;
        },
        15 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[13] +% 0x10);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[7] = abi.read32(0x0801E494);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read32(0x0801E498);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[1] = abi.read32(0x0801E49C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[2]));
            continue :blk 14;
        },
        else => unreachable,
    }
}

/// Mark attackable fog-shrouded ring (`0`, inner hole `0xFF`) for unit `unit_ptr` at `(cx, cy)` (`0x0801E5F8`).
pub fn markUnitFogAttackRangeNative(cx: i16, cy: i16, unit_ptr: u32) void {
    const utype = mem.readU8(unit_ptr);
    const stats = types.UnitStats.entryAddr(utype);
    const base_max = mem.readU8(stats +% types.UnitStats.max_range_off);
    const eff_max: i16 = if (base_max <= 1) @intCast(base_max) else @truncate(co.effectiveMaxRangeNative(unit_ptr));
    markFogShroudedDiamondOnReachGridNative(cx, cy, eff_max, 0);
    if (base_max != 1) {
        const min_r: i16 = @as(i16, @intCast(mem.readU8(stats +% types.UnitStats.min_range_off))) - 1;
        markFogShroudedDiamondOnReachGridNative(cx, cy, min_r, 0xFF);
    }
}

/// Mark attackable fog-shrouded diamond ring for unit `r2` at `(i16 r0, i16 r1)` (`0x0801E5F8`).
pub fn markUnitFogAttackRange() callconv(.c) void {
    if (!abi.enter(0x0801E5F8)) return;
    if (comptime hal.config.is_native) {
        markUnitFogAttackRangeNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[7], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[1], 16));
            rt.r[1] = abi.read32(0x0801E674);
            rt.r[3] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            rt.r[2] = abi.read8(rt.r[0] +% 0x11);
            continue :blk 3;
        },
        2 => {
            abi.fetches(34);
            rt.r[0] = abi.read8(rt.r[0] +% 0x11);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.r[2] = abi.read32(0x0801E678);
            rt.r[12] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[0] = abi.read32(0x0801E67C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0801E680);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read32(0x0801E684);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[3], 0x0);
            if (!abi.call(markFogShroudedDiamondOnReachGrid, 0x0801E6AD)) return;
            continue :blk 6;
        },
        4 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 7;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 7;
        },
        6 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x0801E6E4);
            rt.r[2] = abi.read8(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x11);
            rt.cpuSub(null, rt.r[3], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[0], true);
            continue :blk 3;
        },
        8 => {
            abi.fetches(14);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read8(rt.r[2] +% 0x10);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[3], 0x1);
            rt.cpuSub(&rt.r[3], 0, rt.r[3], true);
            if (!abi.call(markFogShroudedDiamondOnReachGrid, 0x0801E6D7)) return;
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Return `1` if tile `(x, y)` holds a visible/spotted unit allied with the active army (`0x08023D54`).
pub fn isAlliedSpotterAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, x));
    const occ = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell);
    if (occ == 0) return 0;
    if (mem.readU8(ws +% types.MapWorkspace.fog_visibility_layer_off +% cell) == 0) return 0;
    if (mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% cell) == 0) {
        const uptr = mem.unitRecordAddr(mem.unitListBase(), occ);
        if ((mem.readU8(uptr +% 1) & types.UnitRecord.status_spotted_mask) == 0) return 0;
    }
    return @intFromBool(unit.isUnitAlliedWithActiveArmyNative(occ));
}

/// Return `1` in `r0` if tile `(i16 r0, i16 r1)` holds an allied spotter unit (`0x08023D54`).
pub fn isAlliedSpotterAtTile() callconv(.c) void {
    if (!abi.enter(0x08023D54)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isAlliedSpotterAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08023DAC);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[4] = abi.read32(0x08023DB0);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x08023DB4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[4] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        2 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x08023DB8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x08023DBC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 1;
        },
        6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(unit.isUnitAlliedWithActiveArmy, 0x08023DC7)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Return `1` if tile `(x, y)` is visible to `army_id` in Fog of War (handling forest/reef hiding, Sonja pierce, adjacent spotters & air units) (`0x0801E7D8`).
pub fn isTileVisibleInFogNative(army_id: u8, x: u8, y: u8) u8 {
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) == 0) return 1;

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const cell = row_off +% x;
    if (mem.readU8(ws +% types.MapWorkspace.fog_visibility_layer_off +% cell) == 0) return 0;

    const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell) & 0x1F;
    if (!types.isFogHidingTerrain(terrain)) return 1;

    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const pwr: u32 = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
    if (mem.readU8(types.addr.co_data_table +% co_off +% pwr *% types.CoPower.power_active_stride +% types.CoPower.pierce_hiding_off) != 0) {
        return 1;
    }

    const width = mem.readU16(ws);
    const height = mem.readU16(ws +% 2);
    var adj: u16 = 0;
    if (x != 0) adj +%= isAlliedSpotterAtTileNative(@as(i16, x) - 1, @as(i16, y));
    if (y != 0) adj +%= isAlliedSpotterAtTileNative(@as(i16, x), @as(i16, y) - 1);
    if (@as(i32, x) < @as(i32, width) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, x) + 1, @as(i16, y));
    if (@as(i32, y) < @as(i32, height) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, x), @as(i16, y) + 1);
    if (adj != 0) return 1;

    const vis_occ = mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% cell);
    if (vis_occ != 0 and types.isAirUnitType(mem.readU8(mem.unitRecordAddr(mem.unitListBase(), vis_occ)))) {
        return 1;
    }
    return 0;
}

/// Return `1` in `r0` if tile `(u8 r1, u8 r2)` is visible to army `u8 r0` in Fog of War (`0x0801E7D8`).
pub fn isTileVisibleInFog() callconv(.c) void {
    if (!abi.enter(0x0801E7D8)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isTileVisibleInFogNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[9] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 24);
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[4], rt.r[2] >> 24);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(0x0801E860);
            rt.r[12] = rt.r[0];
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x0801E864);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0801E868);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[5], true);
            rt.r[7] = abi.read32(0x0801E86C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 6;
        },
        4 => {
            abi.fetches(10);
            rt.r[1] = abi.read32(0x0801E870);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 9;
        },
        6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(16);
            rt.r[3] = abi.read32(0x0801E874);
            rt.r[0] = abi.read32(0x0801E878);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[2] *% rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[7] << 7);
            rt.r[7] = rt.r[12];
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        10 => {
            abi.fetches(3);
            continue :blk 5;
        },
        11 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 13;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 13;
        },
        13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 14;
        },
        14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        15 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E899)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 16;
        },
        18 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E8AF)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(8);
            rt.r[7] = abi.read32(0x0801E92C);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 19;
        },
        21 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E8CD)) return;
            continue :blk 23;
        },
        22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            continue :blk 24;
        },
        23 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 22;
        },
        24 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        25 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x0801E8E9)) return;
            continue :blk 27;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 26;
        },
        28 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.r[2] = abi.read32(0x0801E930);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 29;
        },
        29 => {
            abi.fetches(15);
            rt.r[0] = abi.read32(0x0801E934);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Return `1` if unit `unit_idx` is visible (not submerged, allied, on allied property, or adjacent to an allied spotter) (`0x08023DD0`).
pub fn isSubmergedUnitVisibleNative(unit_idx: u16) u8 {
    const unit_list = mem.unitListBase();
    const uptr = unit_list +% @as(u32, unit_idx) *% @as(u32, types.unit_record_stride);
    if (uptr == 0) return 1;
    if ((mem.readU8(uptr +% 1) & types.UnitRecord.status_submerged_mask) == 0) return 1;

    const idx_from_ptr: i16 = @bitCast(@as(u16, @truncate(types.UnitRecord.unitIndexFromOffset(uptr -% unit_list))));
    if (unit.isUnitAlliedWithActiveArmyNative(idx_from_ptr)) return 1;

    const tx = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
    const active = mem.readU16(types.addr.active_cursor_state);
    const active_base_unit: u16 = mem.readU16(types.addr.army_unit_base_idx_table +% @as(u32, active) *% 2);

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const tile_byte = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% tx);
    if (unit.isUnitAlliedWithTileOwnerNative(active_base_unit, tile_byte)) return 1;

    const width = mem.readU16(ws);
    const height = mem.readU16(ws +% 2);
    var adj: u16 = 0;
    if (tx != 0) adj = isAlliedSpotterAtTileNative(@as(i16, tx) - 1, @as(i16, ty));
    if (ty != 0) adj +%= isAlliedSpotterAtTileNative(@as(i16, tx), @as(i16, ty) - 1);
    if (@as(i32, tx) < @as(i32, @as(i16, @bitCast(width))) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, tx) + 1, @as(i16, ty));
    if (@as(i32, ty) < @as(i32, @as(i16, @bitCast(height))) - 1) adj +%= isAlliedSpotterAtTileNative(@as(i16, tx), @as(i16, ty) + 1);
    return if (adj != 0) 1 else 0;
}

/// Return `1` in `r0` if unit `u16(r0)` is visible (not hidden submerged) (`0x08023DD0`).
pub fn isSubmergedUnitVisible() callconv(.c) void {
    if (!abi.enter(0x08023DD0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isSubmergedUnitVisibleNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[2] = abi.read32(0x08023EB8);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read8(rt.r[1] +% 0x2);
            rt.r[8] = rt.r[0];
            rt.r[4] = abi.read8(rt.r[1] +% 0x3);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x20);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(7);
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        4 => {
            abi.fetches(16);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 14);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            if (!abi.call(unit.isUnitAlliedWithActiveArmy, 0x08023E19)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(25);
            rt.r[1] = abi.read32(0x08023EBC);
            rt.r[0] = abi.read32(0x08023EC0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[7] = abi.read32(0x08023EC4);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[5] << 1);
            rt.r[4] = abi.read32(0x08023EC8);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[3] = abi.read32(0x08023ECC);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            if (!abi.call(unit.isUnitAlliedWithTileOwner, 0x08023E4D)) return;
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023E5F)) return;
            continue :blk 11;
        },
        10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        11 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            continue :blk 10;
        },
        12 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023E6F)) return;
            continue :blk 14;
        },
        13 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 13;
        },
        15 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023E8B)) return;
            continue :blk 17;
        },
        16 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 16;
        },
        18 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(isAlliedSpotterAtTile, 0x08023EA7)) return;
            continue :blk 20;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 21;
        },
        20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 19;
        },
        21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Propagate `delta` (`+1` / `0xFF`) across Manhattan diamond centered at `(cx, cy)` radius `radius` into fog layer `dst_buf` (`0x0801E948`).
pub fn addVisionDiamondToFogLayerNative(cx: i16, cy: i16, radius: i16, dst_buf: u32, delta: u8, army_id: u8) void {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    if (radius == 0) {
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, cy))))));
        const cell: u32 = @bitCast(row_off +% @as(i32, cx));
        mem.writeU8(dst_buf +% cell, mem.readU8(dst_buf +% cell) +% delta);
        return;
    }

    const y_start: i16 = cy -% radius;
    const y_end: i32 = @as(i32, cy) + @as(i32, radius);
    if (@as(i32, y_start) > y_end) return;

    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));

    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const pwr: u32 = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
    const co_pierce = mem.readU8(types.addr.co_data_table +% co_off +% pwr *% types.CoPower.power_active_stride +% types.CoPower.pierce_hiding_off) != 0;
    const unit_list = mem.unitListBase();

    var y: i16 = y_start;
    var dy: i16 = -%radius;
    while (@as(i32, y) <= y_end) : ({
        y +%= 1;
        dy +%= 1;
    }) {
        if (y < 0 or y >= height) continue;
        const abs_dy: i32 = if (dy < 0) -@as(i32, dy) else @as(i32, dy);
        const x_start: i16 = @truncate(@as(i32, cx) - @as(i32, radius) + abs_dy);
        const x_end: i32 = @as(i32, cx) + @as(i32, radius) - abs_dy;
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));

        var x: i16 = x_start;
        while (@as(i32, x) <= x_end) : (x +%= 1) {
            if (x < 0 or x >= width) continue;
            const cell: u32 = @bitCast(row_off +% @as(i32, x));
            var reveal = co_pierce;
            if (!reveal) {
                const dx_abs: i32 = @intCast(@abs(@as(i32, x) - @as(i32, cx)));
                if (dx_abs + abs_dy <= 1) {
                    reveal = true;
                } else {
                    const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell) & 0x1F;
                    if (!types.isFogHidingTerrain(terrain)) {
                        reveal = true;
                    } else {
                        const occ = mem.readU8(ws +% types.MapWorkspace.unit_occupancy_layer_off +% cell);
                        if (occ != 0 and types.isAirUnitType(mem.readU8(mem.unitRecordAddr(unit_list, occ)))) {
                            reveal = true;
                        }
                    }
                }
            }
            if (reveal) {
                mem.writeU8(dst_buf +% cell, mem.readU8(dst_buf +% cell) +% delta);
            }
        }
    }
}

/// Propagate vision diamond `(r0, r1, r2)` into fog buffer `r3` with stack args `delta=[sp]`, `army=[sp+4]` (`0x0801E948`).
pub fn addVisionDiamondToFogLayer() callconv(.c) void {
    if (!abi.enter(0x0801E948)) return;
    if (comptime hal.config.is_native) {
        const delta: u8 = @truncate(mem.readU32(rt.r[13]));
        const army_id: u8 = @truncate(mem.readU32(rt.r[13] +% 4));
        addVisionDiamondToFogLayerNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            rt.r[3],
            delta,
            army_id,
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(28);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x20;
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            rt.r[3] = abi.read32(rt.r[13] +% 0x40);
            rt.r[4] = abi.read32(rt.r[13] +% 0x44);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            rt.r[10] = rt.r[3];
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[4], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(15);
            rt.cpuSub(&rt.r[0], 0, rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[7], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[7], 16));
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[4], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x0801E9A0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x0801E9A4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801EA10);
            rt.r[9] = rt.r[0];
            abi.write32(rt.r[13] +% 0x18, rt.r[7]);
            abi.write32(rt.r[13] +% 0x10, rt.r[5]);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.write32(rt.r[13] +% 0x14, rt.r[0]);
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x20;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.write32(rt.r[13] +% 0x1C, rt.r[6]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(3);
            continue :blk 9;
        },
        8 => {
            abi.fetches(7);
            rt.r[5] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        9 => {
            abi.fetches(17);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            rt.r[2] = abi.read32(rt.r[13] +% 0x1C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 16));
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 16));
            rt.r[5] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 12;
        },
        10 => {
            abi.fetches(3);
            continue :blk 9;
        },
        11 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0x14);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.r[2] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            rt.r[12] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(3);
            continue :blk 6;
        },
        13 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 14;
        },
        14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 15;
        },
        15 => {
            abi.fetches(15);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[2], 16));
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.r[5] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[7], 16));
            rt.cpuAdd(&rt.r[5], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        16 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            continue :blk 17;
        },
        17 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 18;
        },
        18 => {
            abi.fetches(3);
            continue :blk 19;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(7);
            rt.r[7] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 22;
        },
        21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[7], 0x80);
            abi.setRegNz(&rt.r[7], rt.r[7] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            continue :blk 15;
        },
        22 => {
            abi.fetches(15);
            rt.r[3] = abi.read32(0x0801EA4C);
            rt.r[0] = abi.read32(0x0801EA50);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[2], rt.r[7] << 7);
            rt.r[7] = abi.read32(0x0801EA54);
            rt.r[0] = abi.read8(rt.r[7] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        23 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 25;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            continue :blk 25;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x25, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        26 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.r[2] = rt.r[12];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(&rt.r[3], rt.r[1], rt.r[0], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        27 => {
            abi.fetches(16);
            rt.r[0] = rt.r[9];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[4], 15));
            rt.r[2] = abi.read32(0x0801EB58);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.r[1] +%= rt.r[10];
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 21;
        },
        28 => {
            abi.fetches(3);
            rt.cpuSub(&rt.r[3], rt.r[0], rt.r[1], true);
            continue :blk 29;
        },
        29 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[4], 16));
            rt.r[7] = abi.read32(rt.r[13] +% 0x18);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[7], 16));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },
        30 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },
        31 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 33;
        },
        32 => {
            abi.fetches(3);
            continue :blk 27;
        },
        33 => {
            abi.fetches(19);
            rt.r[0] = rt.r[9];
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 15));
            rt.r[2] = abi.read32(0x0801EB58);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.r[7] = abi.read32(0x0801EB5C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1F);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 35;
            }
            continue :blk 34;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x13, true);
            if (!rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 35;
        },
        35 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0801EB60);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 36;
        },
        36 => {
            abi.fetches(15);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[7] = abi.read32(0x0801EB64);
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 21;
            }
            continue :blk 27;
        },
        else => unreachable,
    }
}

/// Apply vision diamond for `army_id` according to its `flags_1c` viewer mask (`1=primary, 2=secondary, 3=both`) (`0x0801EB68`).
pub fn applyArmyVisionDiamondNative(cx: i16, cy: i16, radius: i16, army_id: i16, delta: u8) void {
    const uarmy: u16 = @bitCast(army_id);
    const mask = mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), uarmy) +% @offsetOf(types.UnitEntity, "flags_1c"));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const p_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_primary_idx));
    const s_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_secondary_idx));
    const army_u8: u8 = @truncate(uarmy);
    if (mask == 1) {
        addVisionDiamondToFogLayerNative(cx, cy, radius, p_buf, delta, army_u8);
    } else if (mask == 2) {
        addVisionDiamondToFogLayerNative(cx, cy, radius, s_buf, delta, army_u8);
    } else if (mask == 3) {
        addVisionDiamondToFogLayerNative(cx, cy, radius, p_buf, delta, army_u8);
        addVisionDiamondToFogLayerNative(cx, cy, radius, s_buf, delta, army_u8);
    }
}

/// Apply army vision diamond `(r0, r1, r2, r3)` with stack arg `delta=[sp]` (`0x0801EB68`).
pub fn applyArmyVisionDiamond() callconv(.c) void {
    if (!abi.enter(0x0801EB68)) return;
    if (comptime hal.config.is_native) {
        const delta: u8 = @truncate(mem.readU32(rt.r[13]));
        applyArmyVisionDiamondNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
            delta,
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(31);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[4] = abi.read32(rt.r[13] +% 0x28);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            rt.r[9] = rt.r[4];
            abi.setRegNz(&rt.r[0], rt.r[3] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 16));
            rt.r[0] = abi.read32(0x0801EBB0);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[3]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(31);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(0x0801EBF0);
            rt.r[3] = abi.read32(0x0801EBF4);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801EBF8);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(addVisionDiamondToFogLayer, 0x0801EBEF)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(31);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(0x0801EC80);
            rt.r[3] = abi.read32(0x0801EC8C);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801EC88);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(addVisionDiamondToFogLayer, 0x0801EC71)) return;
            continue :blk 5;
        },
        8 => {
            abi.fetches(3);
            continue :blk 5;
        },
        9 => {
            abi.fetches(31);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(0x0801EC80);
            rt.r[3] = abi.read32(0x0801EC84);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[3] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 5);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801EC88);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[3], true);
            rt.r[3] = abi.read32(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[4], true);
            rt.r[5] = rt.r[9];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.r[5] = rt.r[10];
            abi.setRegNz(&rt.r[4], rt.r[5] << 24);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[4]);
            if (!abi.call(addVisionDiamondToFogLayer, 0x0801EC37)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Apply or remove (`delta`) unit `unit_idx`'s vision diamond including mountain bonus, CO vision mod, and rain penalty (`0x0801EC90`).
pub fn applyUnitVisionNative(unit_idx: u8, delta: u8) void {
    const unit_list = mem.unitListBase();
    const uptr = mem.unitRecordAddr(unit_list, unit_idx);
    const utype = mem.readU8(uptr);
    if (utype == 0) return;
    if ((mem.readU8(uptr +% 1) & 0x06) == 0x02) return;

    const tx = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
    const ty = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
    var mtn_bonus: i32 = 0;
    if (utype <= 2) {
        const ws = mem.readU32(types.addr.camera_state_ptr);
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
        const terrain = mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% row_off +% tx) & 0x1F;
        if (terrain == types.terrain_id_mountain) mtn_bonus = 3;
    }

    const army_slot: u16 = @truncate(types.UnitRecord.armySlotFromUnitOffset(uptr -% unit_list));
    const mod_ptr = co.unitModifierPtrNative(army_slot, utype);
    const v_mod: i32 = @as(i8, @bitCast(mem.readU8(mod_ptr +% types.CoPower.mod_vision_bonus_off)));
    const base_v: i32 = @as(i32, mem.readU8(types.UnitStats.entryAddr(utype) +% types.UnitStats.base_vision_off)) + v_mod;
    const weather = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    const radius: i32 = if (weather == 2)
        (if (base_v == 1) mtn_bonus + 1 else base_v + mtn_bonus - 1)
    else
        (if (base_v == 0) mtn_bonus + 1 else base_v + mtn_bonus);
    const army_id: i16 = @intCast((@as(u32, unit_idx) >> 6) + 1);
    applyArmyVisionDiamondNative(@intCast(tx), @intCast(ty), @truncate(radius), army_id, delta);
}

/// Apply or remove vision diamond for unit `u8(r0)` with delta `u8(r1)` (`0x0801EC90`).
pub fn applyUnitVision() callconv(.c) void {
    if (!abi.enter(0x0801EC90)) return;
    if (comptime hal.config.is_native) {
        applyUnitVisionNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[1]);
            rt.r[2] = abi.read32(0x0801ED58);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read8(rt.r[7] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[2] = abi.read8(rt.r[7] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            continue :blk 5;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(6);
            rt.r[4] = abi.read8(rt.r[7] +% 0x3);
            rt.r[3] = abi.read8(rt.r[7] +% 0x2);
            rt.cpuSub(null, rt.r[1], 0x2, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(10);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0801ED5C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[6] = abi.read32(0x0801ED60);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read32(0x0801ED64);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if (!rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(44);
            abi.write32(rt.r[13] +% 0x8, rt.r[3]);
            abi.write32(rt.r[13] +% 0xC, rt.r[4]);
            rt.r[12] = rt.r[5];
            rt.r[6] = abi.read32(0x0801ED68);
            rt.r[3] = abi.read8(rt.r[7] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0xE);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0801ED6C);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[5], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x0801ED58);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[4] = abi.read32(0x0801ED70);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[1] << 7);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.r[0] = abi.read32(0x0801ED74);
            rt.r[1] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        8 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x3);
            continue :blk 7;
        },
        9 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            continue :blk 11;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], 0x92);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[2], true);
            continue :blk 11;
        },
        11 => {
            abi.fetches(16);
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.r[6] = rt.r[9];
            rt.cpuAdd(&rt.r[5], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        14 => {
            abi.fetches(3);
            continue :blk 16;
        },
        15 => {
            abi.fetches(36);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.r[1] = abi.read32(0x0801EDF8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read8(rt.r[0] +% 0xE);
            rt.r[5] = abi.read32(0x0801EDFC);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            rt.r[2] = abi.read32(0x0801EE00);
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[0] << 16);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuSub(&rt.r[0], 0, rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 8));
            rt.r[1] = abi.read32(0x0801EE04);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1E);
            abi.setRegNz(&rt.r[0], rt.r[2] << 7);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[4] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },
        16 => {
            abi.fetches(4);
            rt.r[2] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            continue :blk 19;
        },
        17 => {
            abi.fetches(9);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            continue :blk 20;
        },
        18 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x92);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            continue :blk 20;
        },
        19 => {
            abi.fetches(13);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[0] >> 6);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x1, true);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.r[0] = abi.read32(rt.r[13] +% 0x8);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            if (!abi.call(applyArmyVisionDiamond, 0x0801EE51)) return;
            continue :blk 5;
        },
        20 => {
            abi.fetches(16);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuAdd(&rt.r[1], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2C, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(6);
            rt.r[0] = rt.r[12];
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            continue :blk 19;
        },
        22 => {
            abi.fetches(5);
            rt.r[6] = rt.r[12];
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[6], true);
            continue :blk 19;
        },
        else => unreachable,
    }
}

/// Add vision for all alive units (`0..=50`) and owned properties of `army_id` (`0x0801EE60`).
pub fn rebuildArmyFogVisionNative(army_id: u16) void {
    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_id);
    if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 0) return;
    if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) == 0) return;

    const unit_base = mem.readU8(types.addr.army_unit_base_idx_table +% @as(u32, army_id) *% 2);
    var i: u32 = 0;
    while (i <= 50) : (i += 1) {
        applyUnitVisionNative(@truncate(unit_base +% i), 1);
    }

    const ws = mem.readU32(types.addr.camera_state_ptr);
    const width: i16 = @bitCast(mem.readU16(ws));
    const height: i16 = @bitCast(mem.readU16(ws +% 2));
    const owner_bits: i32 = @as(i16, @bitCast(mem.readU16(types.addr.army_tile_owner_mask_table +% @as(u32, army_id) *% 2)));
    var y: i16 = 0;
    while (y < height) : (y +%= 1) {
        const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i32, y))))));
        var x: i16 = 0;
        while (x < width) : (x +%= 1) {
            const cell: u32 = @bitCast(row_off +% @as(i32, x));
            if (@as(i32, mem.readU8(ws +% types.MapWorkspace.fog_overlay_layer_off +% cell) & 0xE0) == owner_bits) {
                applyArmyVisionDiamondNative(x, y, 0, @bitCast(army_id), 1);
            }
        }
    }
}

/// Rebuild fog vision for army `u16(r0)` (`0x0801EE60`).
pub fn rebuildArmyFogVision() callconv(.c) void {
    if (!abi.enter(0x0801EE60)) return;
    if (comptime hal.config.is_native) {
        rebuildArmyFogVisionNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(20);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            rt.r[0] = abi.read32(0x0801EF48);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        2 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1C);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.setRegNz(&rt.r[6], rt.r[2] << 1);
            rt.r[0] = abi.read32(0x0801EF4C);
            rt.cpuAdd(&rt.r[5], rt.r[6], rt.r[0], true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(9);
            rt.r[3] = abi.read8(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(applyUnitVision, 0x0801EEA1)) return;
            continue :blk 5;
        },
        5 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x32, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 6;
        },
        6 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = abi.read32(0x0801EF50);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x0801EF54);
            rt.cpuAdd(&rt.r[6], rt.r[6], rt.r[0], true);
            rt.r[10] = rt.r[6];
            continue :blk 8;
        },
        8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.r[8] = rt.r[3];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },
        9 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x0801EF50);
            abi.setRegNz(&rt.r[6], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[2], rt.r[6] << 1);
            rt.r[9] = rt.r[2];
            rt.r[3] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[7], rt.r[3] << 16);
            continue :blk 11;
        },
        10 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 9);
            rt.r[1] +%= rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[2] = abi.read32(0x0801EF50);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 1;
        },
        11 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read32(0x0801EF58);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[2] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.r[2] = abi.read32(0x0801EF5C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xE0);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[3] = rt.r[10];
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            continue :blk 12;
        },
        12 => {
            abi.fetches(3);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        13 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[7], 16));
            if (!abi.call(applyArmyVisionDiamond, 0x0801EF13)) return;
            continue :blk 14;
        },
        14 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        else => unreachable,
    }
}

/// Reset primary & secondary fog visibility layers and rebuild vision for armies 1..4 when Fog of War is enabled (`0x0801EF60`).
pub fn rebuildAllFogLayersNative() void {
    const fog_on = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const p_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_primary_idx));
    const s_buf = types.MapWorkspace.fogLayerAddr(ws, mem.readU16(types.addr.fog_layer_secondary_idx));
    const active = mem.readU16(types.addr.active_cursor_state);
    if (fog_on != 0 and mem.readU8(mem.entitySlotAddr(mem.entityTableBase(), active) +% @offsetOf(types.UnitEntity, "controller_type")) == 2) {
        initFogVisibilityLayerNative(p_buf);
    } else {
        pathfinding.fillMapByteLayerNative(p_buf, 1 -% fog_on);
    }
    pathfinding.fillMapByteLayerNative(s_buf, 1 -% fog_on);
    if (fog_on != 0) {
        rebuildArmyFogVisionNative(1);
        rebuildArmyFogVisionNative(2);
        rebuildArmyFogVisionNative(3);
        rebuildArmyFogVisionNative(4);
    }
}

/// Reset & rebuild primary and secondary fog visibility layers (`0x0801EF60`).
pub fn rebuildAllFogLayers() callconv(.c) void {
    if (!abi.enter(0x0801EF60)) return;
    if (comptime hal.config.is_native) {
        rebuildAllFogLayersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 14 });
            rt.r[0] = abi.read32(0x0801EF9C);
            rt.r[0] = abi.read8(rt.r[0] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x0801F020);
            rt.r[0] = abi.read32(0x0801F024);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(0x0801F028);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x0801F02C);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[2] +% 0xD);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!abi.call(pathfinding.fillMapByteLayer, 0x0801EFD9)) return;
            continue :blk 3;
        },
        2 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x0801EFA0);
            rt.r[0] = abi.read32(0x0801EFA4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        3 => {
            abi.fetches(20);
            rt.r[2] = abi.read32(0x0801F020);
            rt.r[0] = abi.read32(0x0801F030);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(0x0801F028);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(0x0801F02C);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[2] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!abi.call(pathfinding.fillMapByteLayer, 0x0801EFFD)) return;
            continue :blk 5;
        },
        4 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x0801EFA8);
            rt.r[0] = abi.read32(0x0801EFAC);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.r[0] = abi.read32(0x0801EFB0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(initFogVisibilityLayer, 0x0801EF9B)) return;
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            rt.r[0] = abi.read8(rt.r[4] +% 0xD);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            continue :blk 7;
        },
        6 => {
            abi.fetches(3);
            continue :blk 3;
        },
        7 => {
            abi.fetches(3);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(rebuildArmyFogVision, 0x0801F009)) return;
            continue :blk 10;
        },
        9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(rebuildArmyFogVision, 0x0801F00F)) return;
            continue :blk 11;
        },
        11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(rebuildArmyFogVision, 0x0801F015)) return;
            continue :blk 12;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(rebuildArmyFogVision, 0x0801F01B)) return;
            continue :blk 9;
        },
        else => unreachable,
    }
}

/// Return `1` if cargo of unit type `cargo_unit_type` can unload onto `(x, y)` (`0x080255EC`).
pub fn canUnloadCargoAtTileNative(x: i16, y: i16, cargo_unit_type: u32) u8 {
    if (x < 0 or y < 0) return 0;
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const map_w: i32 = @intCast(mem.readU16(ws +% 0));
    const map_h: i32 = @intCast(mem.readU16(ws +% 2));
    if (x >= map_w or y >= map_h) return 0;
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return 0;
    const terrain_id = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell)) & 0x1F;
    const move_cost: i8 = @bitCast(mem.readU8(
        types.addr.unit_stats_table +% cargo_unit_type *% types.unit_stats_stride +%
            types.UnitStats.terrain_move_cost_off +% terrain_id,
    ));
    return if (move_cost >= 0) 1 else 0;
}

/// Return `1` if cargo unit type `r2` can disembark onto `(i16(r0), i16(r1))` (`0x080255EC`).
pub fn canUnloadCargoAtTile() callconv(.c) void {
    if (!abi.enter(0x080255EC)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canUnloadCargoAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(5);
    abi.pushReg(4);
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const res = canUnloadCargoAtTileNative(x, y, rt.r[2]);
    if (x >= 0) {
        abi.fetches(6);
        if (y >= 0) {
            abi.fetches(7);
            const ws = mem.readU32(types.addr.camera_state_ptr);
            if (x < @as(i32, mem.readU16(ws))) {
                abi.fetches(5);
                if (y < @as(i32, mem.readU16(ws +% 2))) {
                    abi.fetches(14);
                    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
                    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) == 0) {
                        abi.fetches(19);
                    }
                }
            }
        }
    }
    abi.fetches(if (res != 0) @as(u32, 4) else 3);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    abi.popReturnR1();
}

/// Return 4-bit adjacent unload mask (`0x1`=up, `0x2`=down, `0x4`=left, `0x8`=right) around `(x, y)` (`0x0802566C`).
pub fn getCargoUnloadDirectionMaskNative(x: i16, y: i16, cargo_unit_idx: u32) u8 {
    if (cargo_unit_idx == 0) return 0;
    const cargo_ptr = mem.readU32(types.addr.unit_list_ptr) +% cargo_unit_idx *% @as(u32, types.unit_record_stride);
    const cargo_type = mem.readU8(cargo_ptr);
    var mask: u8 = 0;
    if (canUnloadCargoAtTileNative(x -% 1, y, cargo_type) == 1) mask |= 0x4;
    if (canUnloadCargoAtTileNative(x +% 1, y, cargo_type) == 1) mask |= 0x8;
    if (canUnloadCargoAtTileNative(x, y -% 1, cargo_type) == 1) mask |= 0x1;
    if (canUnloadCargoAtTileNative(x, y +% 1, cargo_type) == 1) mask |= 0x2;
    return mask;
}

/// Return 4-bit adjacent unload direction bitmask in `r0` for `(i16(r0), i16(r1), cargo_idx=r2)` (`0x0802566C`).
pub fn getCargoUnloadDirectionMask() callconv(.c) void {
    if (!abi.enter(0x0802566C)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getCargoUnloadDirectionMaskNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
        );
        abi.retLr();
        return;
    }
    abi.fetches(10);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r8 = rt.r[8];
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const cargo_idx = rt.r[2];
    var mask: u32 = 0;
    if (cargo_idx == 0) {
        abi.fetches(4);
    } else {
        abi.fetches(18);
        const cargo_ptr = mem.readU32(types.addr.unit_list_ptr) +% cargo_idx *% @as(u32, types.unit_record_stride);
        const cargo_type = mem.readU8(cargo_ptr);

        rt.r[0] = @bitCast(@as(i32, x -% 1));
        rt.r[1] = @bitCast(@as(i32, y));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256A1)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(3);
            mask = 0x4;
        }

        abi.fetches(9);
        rt.r[0] = @bitCast(@as(i32, x +% 1));
        rt.r[1] = @bitCast(@as(i32, y));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256B9)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(4);
            mask |= 0x8;
        }

        abi.fetches(12);
        rt.r[0] = @bitCast(@as(i32, x));
        rt.r[1] = @bitCast(@as(i32, y -% 1));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256D9)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(4);
            mask |= 0x1;
        }

        abi.fetches(10);
        rt.r[0] = @bitCast(@as(i32, x));
        rt.r[1] = @bitCast(@as(i32, y +% 1));
        rt.r[2] = cargo_type;
        if (!abi.call(canUnloadCargoAtTile, 0x080256F5)) return;
        abi.fetches(6);
        if (@as(u8, @truncate(rt.r[0])) == 1) {
            abi.fetches(6);
            mask = (mask | 0x2) & 0xFF;
        }
        abi.fetches(3);
    }
    abi.setRegNz(&rt.r[0], mask);
    abi.fetches(7);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

fn canTransportUnloadTerrainOkWithAddr(transport_ptr: u32, x: i16, y: i16) struct { ok: bool, tbl_entry_addr: u32, tile_byte: u8 } {
    const unit_type = mem.readU8(transport_ptr);
    const tbl_ptr = mem.readU32(types.UnitStats.entryAddr(unit_type) +% types.UnitStats.transport_table_ptr_off);
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    const terrain_id = tile_byte & 0x1F;
    const tbl_entry_addr = tbl_ptr +% 0x1A +% terrain_id;
    return .{ .ok = mem.readU8(tbl_entry_addr) != 0, .tbl_entry_addr = tbl_entry_addr, .tile_byte = tile_byte };
}

fn canTransportUnloadTerrainOk(transport_ptr: u32, x: i16, y: i16) bool {
    return canTransportUnloadTerrainOkWithAddr(transport_ptr, x, y).ok;
}

fn canTransportUnloadAbi(comptime mode: enum { any, slot0, slot1 }) void {
    abi.fetches(35);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const transport_ptr = rt.r[0];
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[2])));
    var res: u32 = 0;
    const terr_chk = canTransportUnloadTerrainOkWithAddr(transport_ptr, x, y);
    if (!terr_chk.ok) {
        abi.fetches(3);
        rt.r[2] = types.MapWorkspace.fog_overlay_layer_off;
        rt.r[3] = terr_chk.tile_byte;
    } else {
        switch (mode) {
            .any => {
                abi.fetches(7);
                rt.r[0] = @bitCast(@as(i32, x));
                rt.r[1] = @bitCast(@as(i32, y));
                rt.r[2] = mem.readU8(transport_ptr +% 7);
                if (!abi.call(getCargoUnloadDirectionMask, 0x08025991)) return;
                abi.fetches(5);
                if (@as(u8, @truncate(rt.r[0])) != 0) {
                    abi.fetches(4);
                    res = 1;
                } else {
                    abi.fetches(7);
                    rt.r[0] = @bitCast(@as(i32, x));
                    rt.r[1] = @bitCast(@as(i32, y));
                    rt.r[2] = mem.readU8(transport_ptr +% 8);
                    if (!abi.call(getCargoUnloadDirectionMask, 0x080259A1)) return;
                    abi.fetches(5);
                    if (@as(u8, @truncate(rt.r[0])) != 0) {
                        abi.fetches(4);
                        res = 1;
                    } else {
                        abi.fetches(3);
                    }
                }
            },
            .slot0 => {
                abi.fetches(7);
                rt.r[0] = @bitCast(@as(i32, x));
                rt.r[1] = @bitCast(@as(i32, y));
                rt.r[2] = mem.readU8(transport_ptr +% 7);
                if (!abi.call(getCargoUnloadDirectionMask, 0x08025A11)) return;
                abi.fetches(5);
                if (@as(u8, @truncate(rt.r[0])) != 0) {
                    abi.fetches(3);
                    res = 1;
                } else {
                    abi.fetches(4);
                }
            },
            .slot1 => {
                abi.fetches(7);
                rt.r[0] = @bitCast(@as(i32, x));
                rt.r[1] = @bitCast(@as(i32, y));
                rt.r[2] = mem.readU8(transport_ptr +% 8);
                if (!abi.call(getCargoUnloadDirectionMask, 0x08025A81)) return;
                abi.fetches(5);
                if (@as(u8, @truncate(rt.r[0])) != 0) {
                    abi.fetches(3);
                    res = 1;
                } else {
                    abi.fetches(4);
                }
            },
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` if `transport_ptr` at `(x, y)` can unload either cargo slot (`0x08025944`).
pub fn canTransportUnloadAnyCargoNative(transport_ptr: u32, x: i16, y: i16) u8 {
    if (!canTransportUnloadTerrainOk(transport_ptr, x, y)) return 0;
    if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 7)) != 0) return 1;
    if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 8)) != 0) return 1;
    return 0;
}

/// Return `1` if transport `r0` at `(i16(r1), i16(r2))` can unload any carried unit (`0x08025944`).
pub fn canTransportUnloadAnyCargo() callconv(.c) void {
    if (!abi.enter(0x08025944)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canTransportUnloadAnyCargoNative(
            rt.r[0],
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    canTransportUnloadAbi(.any);
}

/// Return `1` if `transport_ptr` at `(x, y)` can unload cargo slot 0 (`0x080259C4`).
pub fn canTransportUnloadSlot0Native(transport_ptr: u32, x: i16, y: i16) u8 {
    if (!canTransportUnloadTerrainOk(transport_ptr, x, y)) return 0;
    return if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 7)) != 0) 1 else 0;
}

/// Return `1` if transport `r0` at `(i16(r1), i16(r2))` can unload cargo slot 0 (`0x080259C4`).
pub fn canTransportUnloadSlot0() callconv(.c) void {
    if (!abi.enter(0x080259C4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canTransportUnloadSlot0Native(
            rt.r[0],
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    canTransportUnloadAbi(.slot0);
}

/// Return `1` if `transport_ptr` at `(x, y)` can unload cargo slot 1 (`0x08025A34`).
pub fn canTransportUnloadSlot1Native(transport_ptr: u32, x: i16, y: i16) u8 {
    if (!canTransportUnloadTerrainOk(transport_ptr, x, y)) return 0;
    return if (getCargoUnloadDirectionMaskNative(x, y, mem.readU8(transport_ptr +% 8)) != 0) 1 else 0;
}

/// Return `1` if transport `r0` at `(i16(r1), i16(r2))` can unload cargo slot 1 (`0x08025A34`).
pub fn canTransportUnloadSlot1() callconv(.c) void {
    if (!abi.enter(0x08025A34)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canTransportUnloadSlot1Native(
            rt.r[0],
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    canTransportUnloadAbi(.slot1);
}

/// Return `1` if `active_unit` can load onto an allied transport at `(x, y)` (`0x08025AA4`).
pub fn canActiveUnitLoadAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const occ_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell));
    if (occ_idx == 0) return 0;
    const sel_idx: i16 = @intCast(mem.readU8(types.addr.selected_unit_idx));
    if (!unit.areUnitsSameTeamNative(occ_idx, sel_idx)) return 0;
    const transport_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, occ_idx) *% @as(u32, types.unit_record_stride);
    const cargo_type = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
    if (!unit.canTransportCarryTypeNative(transport_ptr, cargo_type)) return 0;
    return if (canTransportUnloadTerrainOk(transport_ptr, x, y)) 1 else 0;
}

/// Return `1` if `active_unit` can load onto the transport at `(i16(r0), i16(r1))` (`0x08025AA4`).
pub fn canActiveUnitLoadAtTile() callconv(.c) void {
    if (!abi.enter(0x08025AA4)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canActiveUnitLoadAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    abi.fetches(32);
    abi.pushLr();
    abi.pushReg(7);
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const saved_r10 = rt.r[10];
    const saved_r9 = rt.r[9];
    const saved_r8 = rt.r[8];
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const occ_addr = types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell);
    const occ_idx = mem.readU8(occ_addr);
    var res: u32 = 0;
    if (occ_idx == 0) {
        abi.fetches(3);
        rt.r[2] = occ_addr;
    } else {
        abi.fetches(7);
        rt.r[0] = occ_idx;
        rt.r[1] = mem.readU8(types.addr.selected_unit_idx);
        if (!abi.call(unit.areUnitsSameTeam, 0x08025AEB)) return;
        abi.fetches(5);
        if (@as(u8, @truncate(rt.r[0])) == 0) {
            abi.fetches(3);
        } else {
            abi.fetches(9);
            const transport_ptr = mem.readU32(types.addr.unit_list_ptr) +% @as(u32, occ_idx) *% @as(u32, types.unit_record_stride);
            rt.r[0] = transport_ptr;
            rt.r[1] = mem.readU8(mem.readU32(types.addr.active_unit_ptr));
            if (!abi.call(unit.canTransportCarryType, 0x08025AFF)) return;
            abi.fetches(5);
            if (@as(u8, @truncate(rt.r[0])) == 0) {
                abi.fetches(3);
            } else {
                abi.fetches(28);
                const terr_chk = canTransportUnloadTerrainOkWithAddr(transport_ptr, x, y);
                rt.r[2] = terr_chk.tbl_entry_addr;
                if (terr_chk.ok) {
                    abi.fetches(4);
                    res = 1;
                } else {
                    abi.fetches(3);
                }
            }
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(9);
    rt.r[3] = saved_r8;
    rt.r[8] = saved_r8;
    rt.r[9] = saved_r9;
    rt.r[10] = saved_r10;
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    rt.r[7] = abi.popReg();
    abi.popReturnR1();
}

/// Return `1` if tile `(x, y)` is a capturable property not already owned by an allied army (`0x08025B68`).
pub fn canActiveUnitCaptureTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    const sel_idx: u16 = mem.readU8(types.addr.selected_unit_idx);
    if (unit.isUnitAlliedWithTileOwnerNative(sel_idx, tile_byte)) return 0;
    return switch (tile_byte & 0x1F) {
        0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => 1,
        else => 0,
    };
}

/// Return `1` if `(i16(r0), i16(r1))` is a capturable non-allied property tile (`0x08025B68`).
pub fn canActiveUnitCaptureTile() callconv(.c) void {
    if (!abi.enter(0x08025B68)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = canActiveUnitCaptureTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    abi.fetches(23);
    abi.pushLr();
    abi.pushReg(6);
    abi.pushReg(5);
    abi.pushReg(4);
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    rt.r[0] = mem.readU8(types.addr.selected_unit_idx);
    rt.r[1] = tile_byte;
    if (!abi.call(unit.isUnitAlliedWithTileOwner, 0x08025B93)) return;
    abi.fetches(6);
    var res: u32 = 0;
    if (@as(u8, @truncate(rt.r[0])) == 1) {
        abi.fetches(3);
    } else {
        abi.fetches(17);
        rt.r[2] = types.MapWorkspace.row_table_off;
        const tid = tile_byte & 0x1F;
        if (tid < 0x6 or tid > 0x12) {
            abi.fetches(3);
        } else {
            abi.fetches(7);
            res = switch (tid) {
                0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => 1,
                else => 0,
            };
            abi.fetches(if (res != 0) @as(u32, 4) else 3);
        }
    }
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    rt.r[5] = abi.popReg();
    rt.r[6] = abi.popReg();
    abi.popReturnR1();
}

inline fn isOwnedProductionFacilityTile(tile_byte: u8) u8 {
    if ((tile_byte & 0xE0) != mem.readU16(types.addr.active_army_owner_mask)) return 0;
    return switch (tile_byte & 0x1F) {
        0x0A, 0x0B, 0x0E => 1,
        else => 0,
    };
}

/// Return `1` if tile `(x, y)` is a Base (`0x0A`), Airport (`0x0B`), or Port (`0x0E`) owned by the active army (`0x08025C18`).
pub fn isOwnedProductionFacilityAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const cell = @as(u32, mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))) +% @as(u32, @intCast(x));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    return isOwnedProductionFacilityTile(tile_byte);
}

/// Return `1` if `(i16(r0), i16(r1))` is an active-army Base, Airport, or Port (`0x08025C18`).
pub fn isOwnedProductionFacilityAtTile() callconv(.c) void {
    if (!abi.enter(0x08025C18)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isOwnedProductionFacilityAtTileNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
        );
        abi.retLr();
        return;
    }
    abi.fetches(24);
    abi.pushLr();
    abi.pushReg(4);
    const x: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    const y: i16 = @bitCast(@as(u16, @truncate(rt.r[1])));
    const ws = mem.readU32(types.addr.camera_state_ptr);
    const row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)));
    const tile_byte = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, @as(u32, row) +% @as(u32, @intCast(x))));
    rt.r[2] = row;
    rt.r[3] = tile_byte;
    const res = isOwnedProductionFacilityTile(tile_byte);
    abi.fetches(if (res != 0) @as(u32, 10) else 6);
    abi.setRegNz(&rt.r[0], res);
    abi.fetches(5);
    rt.r[4] = abi.popReg();
    abi.popReturnR1();
}

fn callAbiPreservingLr(func: *const fn () callconv(.c) void, ret_addr: u32) bool {
    const saved_lr = rt.r[14];
    const ok = abi.call(func, ret_addr);
    if (ok) rt.r[14] = saved_lr;
    return ok;
}

/// Copy the `1024`-byte default terrain LUT from ROM into `*(addr.terrain_tile_lut_ptr)` (`0x0801F114`).
pub fn initDefaultTerrainLookupTableNative() void {
    const dst = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var i: u32 = 0;
    while (i < 0x400) : (i += 1) {
        mem.writeU8(dst +% i, mem.readU8(types.addr.default_terrain_lut_rom +% i));
    }
}

/// Copy `1024`-byte default terrain LUT from ROM (`0x0801F114`).
pub fn initDefaultTerrainLookupTable() callconv(.c) void {
    if (!abi.enter(0x0801F114)) return;
    if (comptime hal.config.is_native) {
        initDefaultTerrainLookupTableNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[5] = abi.read32(0x0801F134);
            rt.r[0] = abi.read32(0x0801F138);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[4] = abi.read32(0x0801F13C);
            continue :blk 1;
        },1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.cpuSub(null, rt.r[2], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Load custom design map `map_id` into `MapWorkspace` and translate terrain tiles (`0x0801F28C`).
pub fn loadCustomMapLayoutNative(map_id: u16) void {
    const ws0 = mem.cameraStateAddr();
    rt.r[0] = @as(u8, @truncate(map_id +% 0x5C));
    rt.r[1] = ws0 +% types.map_meta_4722_off;
    _ = callAbiPreservingLr(campaign.func_0803F348, 0x0801F2AB);

    const ws = mem.cameraStateAddr();
    var off: u32 = 0x04;
    while (off <= 0x10) : (off += 2) {
        mem.writeU16(ws +% off, 0);
    }
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws +% 2)));
    const lut_base = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const ws_cur = mem.cameraStateAddr();
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(y)));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell = row_off +% @as(u32, @intCast(x));
            const terrain = mem.readU16(types.MapWorkspace.tileAddrU16(ws_cur, types.MapWorkspace.terrain_layer_off, cell));
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_cur, types.MapWorkspace.fog_overlay_layer_off, cell), mem.readU8(lut_base +% terrain));
        }
    }
}

/// Load custom map layout for `u16(r0)` (`0x0801F28C`).
pub fn loadCustomMapLayout() callconv(.c) void {
    if (!abi.enter(0x0801F28C)) return;
    if (comptime hal.config.is_native) {
        loadCustomMapLayoutNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.r[4] = abi.read32(0x0801F334);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[2] = abi.read32(0x0801F338);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            if (!abi.call(campaign.func_0803F348, 0x0801F2AB)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(15);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[1] +% 0x4, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[0]));
            abi.write16(rt.r[1] +% 0x10, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[1], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },3 => {
            abi.fetches(5);
            rt.r[9] = rt.r[4];
            rt.r[7] = abi.read32(0x0801F33C);
            rt.r[10] = rt.r[7];
            continue :blk 4;
        },4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x1, true);
            rt.r[12] = rt.r[7];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(8);
            rt.r[5] = abi.read32(0x0801F334);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            rt.r[6] = rt.r[10];
            rt.r[0] = abi.read32(0x0801F340);
            rt.r[8] = rt.r[0];
            continue :blk 7;
        },6 => {
            abi.fetches(8);
            rt.r[2] = rt.r[12];
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 2;
        },7 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(rt.r[5] +% 0x0);
            rt.r[2] = rt.r[8];
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 1);
            rt.r[7] = abi.read32(0x0801F344);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x0801F348);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            continue :blk 8;
        },8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            rt.r[0] = abi.read32(rt.r[5] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Load standard or custom map `map_id` into `MapWorkspace` (`0x0801F17C`).
pub fn loadMapLayoutNative(map_id: u16) void {
    if ((@as(u32, map_id) -% 0xA4) <= 0xB) {
        loadCustomMapLayoutNative(map_id);
        return;
    }
    openTileInfoScreenOrMapTilesNative(map_id);

    const ws = mem.cameraStateAddr();
    const info_ptr = mem.readU32(types.addr.tile_info_proc_ptr);
    mem.writeU16(ws +% 0, mem.readU16(info_ptr +% 0));
    mem.writeU16(ws +% 2, mem.readU16(info_ptr +% 2));
    var off: u32 = 0x04;
    while (off <= 0x10) : (off += 2) {
        mem.writeU16(ws +% off, 0);
    }

    rt.r[1] = getTileInfoParamWordNative(map_id);
    rt.r[0] = ws +% types.map_meta_4722_off;
    _ = callAbiPreservingLr(low_peel_4.func_0803F0C8, 0x0801F1D5);

    mem.writeU8(mem.cameraStateAddr() +% types.map_meta_473b_off, getTileInfoCategoryByteNative(map_id));

    buildMapRowOffsetTableNative();

    const ws_after = mem.cameraStateAddr();
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws_after)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws_after +% 2)));
    const lut_base = mem.readU32(types.addr.terrain_tile_lut_ptr);
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const ws_cur = mem.cameraStateAddr();
        const src_ptr = mem.readU32(types.addr.tile_info_proc_ptr);
        const row_off: u32 = mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(y)));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell = row_off +% @as(u32, @intCast(x));
            const tile = mem.readU16(src_ptr +% (cell << 1) +% 4);
            mem.writeU16(types.MapWorkspace.tileAddrU16(ws_cur, types.MapWorkspace.terrain_layer_off, cell), tile);
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_cur, types.MapWorkspace.fog_overlay_layer_off, cell), mem.readU8(lut_base +% tile));
        }
    }

    _ = callAbiPreservingLr(battle.func_080226A4, 0x0801F25D);
}

/// Load standard or custom map layout for `u16(r0)` (`0x0801F17C`).
pub fn loadMapLayout() callconv(.c) void {
    if (!abi.enter(0x0801F17C)) return;
    if (comptime hal.config.is_native) {
        loadMapLayoutNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(openTileInfoScreenOrMapTiles, 0x0801F1A3)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(loadCustomMapLayout, 0x0801F197)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(23);
            rt.r[6] = abi.read32(0x0801F26C);
            rt.r[4] = abi.read32(rt.r[6] +% 0x0);
            rt.r[7] = abi.read32(0x0801F270);
            rt.r[2] = abi.read32(rt.r[7] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[2] +% 0x2);
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[1]));
            abi.write16(rt.r[4] +% 0x4, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x6, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x8, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0xA, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0xC, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0xE, @truncate(rt.r[0]));
            abi.write16(rt.r[4] +% 0x10, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801F274);
            rt.cpuAdd(&rt.r[4], rt.r[4], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(getTileInfoParamWord, 0x0801F1CD)) return;
            continue :blk 5;
        },4 => {
            abi.fetches(3);
            continue :blk 6;
        },5 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            if (!abi.call(low_peel_4.func_0803F0C8, 0x0801F1D5)) return;
            continue :blk 7;
        },6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },7 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(getTileInfoCategoryByte, 0x0801F1DB)) return;
            continue :blk 8;
        },8 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(rt.r[6] +% 0x0);
            rt.r[2] = abi.read32(0x0801F278);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(buildMapRowOffsetTable, 0x0801F1E7)) return;
            continue :blk 9;
        },9 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },10 => {
            abi.fetches(3);
            rt.r[10] = rt.r[6];
            continue :blk 12;
        },11 => {
            abi.fetches(4);
            if (!abi.call(battle.func_080226A4, 0x0801F25D)) return;
            continue :blk 6;
        },12 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[4] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[9] = rt.r[7];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },13 => {
            abi.fetches(9);
            rt.r[6] = abi.read32(0x0801F26C);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.r[8] = rt.r[1];
            rt.r[0] = abi.read32(0x0801F270);
            rt.r[12] = rt.r[0];
            rt.r[1] = abi.read32(0x0801F27C);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            continue :blk 15;
        },14 => {
            abi.fetches(8);
            rt.r[1] = rt.r[9];
            rt.r[2] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },15 => {
            abi.fetches(32);
            rt.r[2] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            rt.r[4] = abi.read32(0x0801F280);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[4], true);
            rt.r[3] +%= rt.r[8];
            rt.r[7] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read16(rt.r[0] +% 0x4);
            rt.r[7] = abi.read32(0x0801F284);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[5], true);
            rt.r[1] = abi.read32(0x0801F288);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[7] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.r[0] = abi.read32(rt.r[6] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },
        else => unreachable,
    }
}

/// Count total properties and peak per-army property count (+1) for active `map_id` (`0x0801F34C`).
pub fn countMapFactoriesAndCitiesNative(out_cities: u32, out_factories: u32) void {
    const map_id = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.map_id_off);
    if (@as(u8, map_id +% 0x5C) <= 0xB) {
        const rec = types.addr.save_records +% (@as(u32, map_id -% 0xA4) << 5);
        mem.writeU8(out_factories, mem.readU8(rec +% 0x1B));
        mem.writeU8(out_cities, mem.readU8(rec +% 0x1C));
        return;
    }

    loadMapLayoutNative(map_id);
    var counts = [_]u8{ 0, 0, 0, 0, 0, 0 };
    const ws = mem.cameraStateAddr();
    const height = mem.readU16(ws +% 2);
    const width = mem.readU16(ws);
    var y: u8 = 0;
    while (y < height) : (y +%= 1) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
        var x: u8 = 0;
        while (x < width) : (x +%= 1) {
            const cell: u32 = @as(u32, row_off) +% x;
            const tile = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            switch (tile & 0x1F) {
                0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => {
                    counts[5] +%= 1;
                    counts[tile >> 5] +%= 1;
                },
                else => {},
            }
        }
    }
    counts[0] = 0;
    for (counts[0..5]) |c| {
        if (c > counts[0]) counts[0] = c;
    }
    mem.writeU8(out_factories, counts[5]);
    mem.writeU8(out_cities, counts[0] +% 1);
}

/// Count map property totals into `*(u8*)r0` and `*(u8*)r1` (`0x0801F34C`).
pub fn countMapFactoriesAndCities() callconv(.c) void {
    if (!abi.enter(0x0801F34C)) return;
    if (comptime hal.config.is_native) {
        countMapFactoriesAndCitiesNative(rt.r[0], rt.r[1]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x8;
            rt.r[8] = rt.r[0];
            rt.r[9] = rt.r[1];
            rt.r[2] = abi.read32(0x0801F384);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            if (!abi.call(loadMapLayout, 0x0801F393)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(16);
            rt.r[1] = abi.read32(0x0801F388);
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.r[3] = rt.r[9];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read8(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0xA4, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1C);
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            continue :blk 5;
        },4 => {
            abi.fetches(11);
            rt.r[7] = rt.r[8];
            abi.write8(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },5 => {
            abi.fetches(10);
            rt.r[2] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x5, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 6;
        },6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = abi.read32(0x0801F3B0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            continue :blk 7;
        },7 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 9;
            }
            continue :blk 8;
        },8 => {
            abi.fetches(6);
            rt.r[1] = rt.r[13];
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x0);
            continue :blk 10;
        },9 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            continue :blk 11;
        },10 => {
            abi.fetches(8);
            rt.r[7] = rt.r[13];
            rt.cpuAdd(&rt.r[0], rt.r[7], rt.r[3], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 13;
            }
            continue :blk 12;
        },11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 14;
            }
            continue :blk 15;
        },12 => {
            abi.fetches(3);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 13;
        },13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[3], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 10;
            }
            continue :blk 16;
        },14 => {
            abi.fetches(18);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.r[7] = abi.read32(0x0801F3E8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[7] = abi.read32(0x0801F3EC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 7;
        },16 => {
            abi.fetches(9);
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.r[3] = rt.r[9];
            abi.write8(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            continue :blk 4;
        },17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F3F0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801F428 => continue :blk 19,
                0x0801F450 => continue :blk 18,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },18 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            continue :blk 11;
        },19 => {
            abi.fetches(22);
            rt.r[1] = rt.r[13];
            rt.r[0] = rt.r[13];
            rt.r[0] = abi.read8(rt.r[0] +% 0x5);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write8(rt.r[1] +% 0x5, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[7] = abi.read32(0x0801F4B0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[2] = abi.read32(0x0801F4B4);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 5);
            rt.r[0] +%= rt.r[13];
            rt.r[1] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            continue :blk 18;
        },
        else => unreachable,
    }
}

/// Rebuild AI zone property list (`ai_zone_table_ptr`), `ai_zone_layer`, entity `+0x10`, and `map_effect_overlay_list` (`0x0801F4B8`).
pub fn rebuildMapPropertyListsNative() void {
    const ws0 = mem.cameraStateAddr();
    pathfinding.bindReachabilityGridNative(ws0 +% types.MapWorkspace.ai_zone_layer_off);
    fillReachabilityGridNative(0xFF);

    const entity_base = mem.entityTableBase();
    var slot: u32 = 0;
    while (slot < 4) : (slot += 1) {
        mem.writeU8(mem.entitySlotAddr(entity_base, slot) +% types.UnitEntity.zone_prop_count_10_off, 0);
    }

    const ws_head = mem.cameraStateAddr();
    const width: i32 = @as(i16, @bitCast(mem.readU16(ws_head)));
    const height: i32 = @as(i16, @bitCast(mem.readU16(ws_head +% 2)));
    const zone_tbl = mem.readU32(types.addr.ai_zone_table_ptr);

    var zone_count: u32 = 0;
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const ws = mem.cameraStateAddr();
            const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(y)))));
            const cell: u32 = @bitCast(row_off +% x);
            const tile = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            const tid = tile & 0x1F;
            switch (tid) {
                0x06, 0x08, 0x0A, 0x0B, 0x0E, 0x11, 0x12 => {
                    const ent = mem.entitySlotAddr(entity_base, tile >> 5);
                    mem.writeU8(ent +% types.UnitEntity.zone_prop_count_10_off, mem.readU8(ent +% types.UnitEntity.zone_prop_count_10_off) +% 1);
                    mem.writeU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.ai_zone_layer_off, cell), @truncate(zone_count));
                    const entry = zone_tbl +% (zone_count << 3);
                    mem.writeU8(entry +% 0, tid);
                    mem.writeU8(entry +% 1, @truncate(@as(u32, @bitCast(x))));
                    mem.writeU8(entry +% 2, @truncate(@as(u32, @bitCast(y))));
                    mem.writeU8(entry +% 3, 0);
                    zone_count +%= 1;
                },
                else => {},
            }
        }
    }

    mem.writeU8(zone_tbl +% (zone_count << 3), 0xFF);
    mem.writeU8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off, 1);

    var overlay_count: u32 = 0;
    var ry: i32 = height - 1;
    while (ry >= 0) : (ry -= 1) {
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const ws = mem.cameraStateAddr();
            const row_off: i32 = @as(i16, @bitCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(ry)))));
            const cell: u32 = @bitCast(row_off +% x);
            const tile = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
            const tid = tile & 0x1F;
            const is_prop = switch (tid) {
                0x0A, 0x0B, 0x0E => blk: {
                    mem.writeU8(types.addr.battle_ui_state +% types.BattleUiState.neutral_hq_flag_off, 0);
                    break :blk true;
                },
                0x06, 0x08, 0x11, 0x12 => true,
                else => false,
            };
            if (is_prop) {
                const entry = types.addr.map_effect_overlay_list +% (overlay_count << 2);
                mem.writeU8(entry +% 0, tile);
                mem.writeU8(entry +% 1, @truncate(@as(u32, @bitCast(x))));
                mem.writeU8(entry +% 2, @truncate(@as(u32, @bitCast(ry))));
                overlay_count +%= 1;
            }
        }
    }
    mem.writeU8(types.addr.map_effect_overlay_list +% (overlay_count << 2), 0xFF);
}

/// Rebuild AI zone and map-effect property lists (`0x0801F4B8`).
pub fn rebuildMapPropertyLists() callconv(.c) void {
    if (!abi.enter(0x0801F4B8)) return;
    if (comptime hal.config.is_native) {
        rebuildMapPropertyListsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[0] = abi.read32(0x0801F508);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x0801F50C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            if (!abi.call(pathfinding.bindReachabilityGrid, 0x0801F4D5)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0xFF);
            if (!abi.call(fillReachabilityGrid, 0x0801F4DB)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[2] = abi.read32(0x0801F510);
            abi.setRegNz(&rt.r[3], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.setRegNz(&rt.r[6], 0x4);
            continue :blk 3;
        },3 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[0] +% 0x10, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            rt.cpuSub(&rt.r[6], rt.r[6], 0x1, true);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 3;
            }
            continue :blk 4;
        },4 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[12] = rt.r[2];
            rt.r[1] = abi.read32(0x0801F508);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[8] = rt.r[1];
            rt.r[3] = abi.read32(0x0801F514);
            rt.r[10] = rt.r[3];
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[4] << 3);
            rt.r[3] = abi.read32(0x0801F518);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            continue :blk 5;
        },5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[12], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 7;
        },6 => {
            abi.fetches(20);
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x47, true);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[9] = rt.r[2];
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            rt.r[12] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 9;
        },7 => {
            abi.fetches(3);
            continue :blk 10;
        },8 => {
            abi.fetches(16);
            rt.r[2] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[2] << 2);
            rt.r[3] = abi.read32(0x0801F748);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[1], 0xFF);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },9 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[12];
            rt.cpuSub(&rt.r[3], rt.r[3], 0x1, true);
            continue :blk 11;
        },10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[12];
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            continue :blk 12;
        },11 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 14;
        },12 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[6], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },13 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[4] = abi.read32(0x0801F6A8);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[4] = abi.read32(0x0801F6AC);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 18;
            }
            continue :blk 17;
        },14 => {
            abi.fetches(5);
            rt.r[12] = rt.r[3];
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },15 => {
            abi.fetches(3);
            continue :blk 19;
        },16 => {
            abi.fetches(6);
            rt.r[4] = abi.read32(rt.r[13] +% 0x0);
            rt.r[12] = rt.r[4];
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 5;
        },17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F6B0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801F6F0 => continue :blk 21,
                0x0801F71A => continue :blk 18,
                0x0801F6E8 => continue :blk 20,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },18 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 11;
        },19 => {
            abi.fetches(20);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = rt.r[12];
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[3] = abi.read32(0x0801F558);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[4] = abi.read32(0x0801F55C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x6, true);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0xC, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 23;
            }
            continue :blk 22;
        },20 => {
            abi.fetches(6);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x47, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 21;
        },21 => {
            abi.fetches(23);
            rt.r[0] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F748);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[4] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.r[4] = abi.read32(0x0801F74C);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[4] = abi.read32(0x0801F750);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[6]));
            rt.r[0] = rt.r[12];
            abi.write8(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[9] +%= rt.r[1];
            continue :blk 18;
        },22 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x0801F560);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801F598 => continue :blk 24,
                0x0801F614 => continue :blk 23,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[6], rt.r[6], 0x1, true);
            rt.r[1] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[3] << 3);
            continue :blk 12;
        },24 => {
            abi.fetches(64);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read32(0x0801F668);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[5] = abi.read32(0x0801F66C);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 5);
            rt.r[4] = abi.read32(0x0801F670);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x10);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write8(rt.r[0] +% 0x10, @truncate(rt.r[1]));
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[7], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x0801F674);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[4] = rt.r[9];
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = rt.r[10];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[2], rt.r[4], true);
            rt.r[0] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[7], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x1F);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.write8(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[10];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[0] +% 0x1, @truncate(rt.r[6]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[3] = rt.r[12];
            abi.write8(rt.r[0] +% 0x2, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            abi.write8(rt.r[2] +% 0x3, @truncate(rt.r[4]));
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] +%= rt.r[0];
            continue :blk 23;
        },
        else => unreachable,
    }
}

/// Redraw all 16 viewport terrain rows around the current camera and mark BG dirty (`0x0801F75C`).
pub fn redrawFullViewportTerrainNative() void {
    var row: i32 = 0;
    while (row < 16) : (row += 1) {
        const ws = mem.cameraStateAddr();
        const cam_tile_px_x: i32 = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 4)));
        const cam_tile_x: i32 = mem.readU16(ws +% 0xC);
        const cam_tile_px_y: i32 = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% 6)));
        const cam_tile_y: i32 = mem.readU16(ws +% 0xE);
        drawOverlayTerrainColStripNative(
            @truncate(@as(u32, @bitCast(cam_tile_px_x -% cam_tile_x))),
            @truncate(@as(u32, @bitCast(row +% cam_tile_px_y -% cam_tile_y))),
            @truncate(@as(u32, @bitCast(cam_tile_px_x))),
            @truncate(@as(u32, @bitCast(row +% cam_tile_px_y))),
        );
    }
    _ = callAbiPreservingLr(low_peel_1.func_08011834, 0x0801F7A5);
}

/// Redraw full viewport terrain tilemap (`0x0801F75C`).
pub fn redrawFullViewportTerrain() callconv(.c) void {
    if (!abi.enter(0x0801F75C)) return;
    if (comptime hal.config.is_native) {
        redrawFullViewportTerrainNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(4);
            pushRegs(&.{ 4, 5, 14 });
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },1 => {
            abi.fetches(28);
            rt.r[0] = abi.read32(0x0801F7AC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[4] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.r[5] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            rt.cpuAdd(&rt.r[3], rt.r[4], rt.r[3], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(drawOverlayTerrainColStrip, 0x0801F795)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[5], rt.r[4] >> 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x0801F7A5)) return;
            continue :blk 4;
        },4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Step animated terrain and unit tile frames when pending DMA load `<= 0x1000` (`0x0801F824`).
pub fn tickMapTerrainAndUnitAnimNative() void {
    _ = callAbiPreservingLr(low_peel_3.func_0800FD10, 0x0801F82B);
    const pending: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    if (pending > 0x1000) return;

    const t_cnt = mem.readU32(types.addr.terrain_anim_counter) +% 1;
    mem.writeU32(types.addr.terrain_anim_counter, t_cnt);
    const t_frame = t_cnt % 0x70;
    const t_slot: ?struct { idx: u32, ret: u32 } = switch (t_frame) {
        0 => .{ .idx = 0, .ret = 0x0801F885 },
        14 => .{ .idx = 1, .ret = 0x0801F88D },
        28 => .{ .idx = 2, .ret = 0x0801F895 },
        42 => .{ .idx = 3, .ret = 0x0801F89D },
        56 => .{ .idx = 4, .ret = 0x0801F8A5 },
        70 => .{ .idx = 5, .ret = 0x0801F8AD },
        84 => .{ .idx = 6, .ret = 0x0801F8B5 },
        98 => .{ .idx = 7, .ret = 0x0801F8BD },
        else => null,
    };
    if (t_slot) |s| {
        rt.r[0] = s.idx;
        _ = callAbiPreservingLr(func_0801F7EC, s.ret);
        return;
    }

    const u_cnt = mem.readU32(types.addr.unit_anim_counter) +% 1;
    mem.writeU32(types.addr.unit_anim_counter, u_cnt);
    const u_frame = u_cnt % 0x64;
    const u_slot: ?struct { idx: u32, ret: u32 } = switch (u_frame) {
        0 => .{ .idx = 0, .ret = 0x0801FA4F },
        1 => .{ .idx = 1, .ret = 0x0801FA57 },
        22, 86 => .{ .idx = 2, .ret = 0x0801FA87 },
        23 => .{ .idx = 3, .ret = 0x0801FA5F },
        36, 72 => .{ .idx = 4, .ret = 0x0801FA77 },
        37, 73 => .{ .idx = 5, .ret = 0x0801FA7F },
        50 => .{ .idx = 6, .ret = 0x0801FA67 },
        51 => .{ .idx = 7, .ret = 0x0801FA6F },
        87 => .{ .idx = 3, .ret = 0x0801FA8F },
        else => null,
    };
    if (u_slot) |s| {
        rt.r[0] = s.idx;
        _ = callAbiPreservingLr(unit.func_0801F7B0, s.ret);
    }
}

/// Step animated terrain/unit tile frames (`0x0801F824`).
pub fn tickMapTerrainAndUnitAnim() callconv(.c) void {
    if (!abi.enter(0x0801F824)) return;
    if (comptime hal.config.is_native) {
        tickMapTerrainAndUnitAnimNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(low_peel_3.func_0800FD10, 0x0801F82B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(10);
            rt.r[0] = types.addr.terrain_anim_counter;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x70);
            if (!math.modUnsigned32Call(0x0801F847)) return;
            continue :blk 4;
        },
        3 => {
            abi.fetches(3);
            continue :blk 5;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2A, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },
        5 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2A, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 9;
            }
            continue :blk 8;
        },
        7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(func_0801F7EC, 0x0801F89D)) return;
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },
        9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        10 => {
            abi.fetches(3);
            continue :blk 5;
        },
        11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        12 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(func_0801F7EC, 0x0801F88D)) return;
            continue :blk 17;
        },
        13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x46, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 19;
            }
            continue :blk 18;
        },
        14 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(func_0801F7EC, 0x0801F8AD)) return;
            continue :blk 20;
        },
        15 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1C, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        17 => {
            abi.fetches(3);
            continue :blk 5;
        },
        18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x38, true);
            if (rt.CPU_Z) {
                continue :blk 26;
            }
            continue :blk 25;
        },
        19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x54, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },
        20 => {
            abi.fetches(3);
            continue :blk 5;
        },
        21 => {
            abi.fetches(3);
            continue :blk 29;
        },
        22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(func_0801F7EC, 0x0801F885)) return;
            continue :blk 30;
        },
        23 => {
            abi.fetches(3);
            continue :blk 29;
        },
        24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(func_0801F7EC, 0x0801F895)) return;
            continue :blk 31;
        },
        25 => {
            abi.fetches(3);
            continue :blk 29;
        },
        26 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(func_0801F7EC, 0x0801F8A5)) return;
            continue :blk 32;
        },
        27 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x62, true);
            if (rt.CPU_Z) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(func_0801F7EC, 0x0801F8B5)) return;
            continue :blk 35;
        },
        29 => {
            abi.fetches(10);
            rt.r[0] = types.addr.unit_anim_counter;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x64);
            if (!math.modUnsigned32Call(0x0801F8CF)) return;
            continue :blk 36;
        },
        30 => {
            abi.fetches(3);
            continue :blk 5;
        },
        31 => {
            abi.fetches(3);
            continue :blk 5;
        },
        32 => {
            abi.fetches(3);
            continue :blk 5;
        },
        33 => {
            abi.fetches(3);
            continue :blk 29;
        },
        34 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(func_0801F7EC, 0x0801F8BD)) return;
            continue :blk 37;
        },
        35 => {
            abi.fetches(3);
            continue :blk 5;
        },
        36 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x57, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        37 => {
            abi.fetches(3);
            continue :blk 5;
        },
        38 => {
            abi.fetches(3);
            continue :blk 5;
        },
        39 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = 0x0801F8E8;
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x0801FA48 => continue :blk 40,
                0x0801FA50 => continue :blk 41,
                0x0801FA8E => continue :blk 5,
                0x0801FA80 => continue :blk 47,
                0x0801FA58 => continue :blk 42,
                0x0801FA70 => continue :blk 45,
                0x0801FA78 => continue :blk 46,
                0x0801FA60 => continue :blk 43,
                0x0801FA68 => continue :blk 44,
                0x0801FA88 => continue :blk 48,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },
        40 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x0);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA4F)) return;
            continue :blk 49;
        },
        41 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x1);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA57)) return;
            continue :blk 50;
        },
        42 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA5F)) return;
            continue :blk 51;
        },
        43 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x6);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA67)) return;
            continue :blk 52;
        },
        44 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x7);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA6F)) return;
            continue :blk 53;
        },
        45 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA77)) return;
            continue :blk 54;
        },
        46 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x5);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA7F)) return;
            continue :blk 55;
        },
        47 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA87)) return;
            continue :blk 56;
        },
        48 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x3);
            if (!abi.call(unit.func_0801F7B0, 0x0801FA8F)) return;
            continue :blk 5;
        },
        49, 50, 51, 52, 53, 54, 55, 56 => {
            abi.fetches(3);
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Step animated shoreline tiles in VRAM (`0x0600_3EC0`) when pending DMA load `<= 0x1000` (`0x0801FA94`).
pub fn tickMapShorelineTileAnimNative() void {
    _ = callAbiPreservingLr(low_peel_3.func_0800FD10, 0x0801FA9B);
    const pending: i16 = @bitCast(@as(u16, @truncate(rt.r[0])));
    if (pending > 0x1000) return;

    const cnt = mem.readU32(types.addr.shoreline_anim_counter) +% 1;
    mem.writeU32(types.addr.shoreline_anim_counter, cnt);
    const frame = cnt % 0x32;
    const hit: ?struct { src: u32, ret: u32 } = switch (frame) {
        0 => .{ .src = types.addr.shoreline_anim_tiles_0, .ret = 0x0801FAF1 },
        17 => .{ .src = types.addr.shoreline_anim_tiles_1, .ret = 0x0801FAF1 },
        25 => .{ .src = types.addr.shoreline_anim_tiles_2, .ret = 0x0801FAF1 },
        42 => .{ .src = types.addr.shoreline_anim_tiles_1, .ret = 0x0801FB09 },
        else => null,
    };
    if (hit) |h| {
        rt.r[0] = h.src;
        rt.r[1] = types.addr.vram_shoreline_anim_dst;
        rt.r[2] = 0xD00;
        _ = callAbiPreservingLr(dma.copyAutoAbi, h.ret);
    }
}

/// Step animated shoreline tiles in VRAM (`0x0801FA94`).
pub fn tickMapShorelineTileAnim() callconv(.c) void {
    if (!abi.enter(0x0801FA94)) return;
    if (comptime hal.config.is_native) {
        tickMapShorelineTileAnimNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(5);
            abi.pushLr();
            if (!abi.call(low_peel_3.func_0800FD10, 0x0801FA9B)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 21);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(10);
            rt.r[0] = types.addr.shoreline_anim_counter;
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[0] +% 0x0, rt.r[1]);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x32);
            if (!math.modUnsigned32Call(0x0801FAB5)) return;
            continue :blk 4;
        },
        4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x11, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        6 => {
            abi.fetches(4);
            rt.r[0] = types.addr.shoreline_anim_tiles_1;
            continue :blk 9;
        },
        7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },
        9 => {
            abi.fetches(7);
            rt.r[1] = types.addr.vram_shoreline_anim_dst;
            abi.setRegNz(&rt.r[2], 0xD0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x0801FAF1)) return;
            continue :blk 14;
        },
        10 => {
            abi.fetches(3);
            continue :blk 2;
        },
        11 => {
            abi.fetches(4);
            rt.r[0] = types.addr.shoreline_anim_tiles_0;
            continue :blk 9;
        },
        12 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2A, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },
        13 => {
            abi.fetches(3);
            rt.r[0] = types.addr.shoreline_anim_tiles_2;
            continue :blk 9;
        },
        14, 15 => {
            abi.fetches(3);
            continue :blk 2;
        },
        16 => {
            abi.fetches(4);
            rt.r[0] = types.addr.shoreline_anim_tiles_1;
            rt.r[1] = types.addr.vram_shoreline_anim_dst;
            continue :blk 17;
        },
        17 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[2], 0xD0);
            continue :blk 18;
        },
        18 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[2], rt.r[2] << 4);
            if (!dma.copyAutoAbiCall(0x0801FB09)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Write a 2x2 unit tilemap block (`bg_dst + 0, +2, +0x40, +0x42`) with status/HP/cargo/submerged badges (`0x0801FB14`).
pub fn drawUnitMapMetaTileNative(
    bg_dst: u32,
    unit_type: u8,
    army_slot_or_acted: u16,
    has_cargo: u8,
    facing_or_flag: u8,
    hp_disp: u16,
    submerged: u16,
    show_hp: u8,
) void {
    var unit_idx: u16 = army_slot_or_acted;
    var pal_base: u16 = undefined;
    if (unit_idx == 0x100) {
        unit_idx = mem.readU16(types.addr.active_army_unit_base);
        pal_base = mem.readU16(types.addr.unit_map_tile_palette_table);
    } else {
        pal_base = mem.readU16(types.addr.unit_map_tile_palette_table +% (((@as(u32, unit_idx) >> 6) +% 1) << 1));
    }

    const cargo_flag: u8 = if (has_cargo != 0) 1 else 0;
    const army_slot: u32 = @as(u32, unit_idx) >> 6;
    rt.r[0] = army_slot +% 1;
    _ = callAbiPreservingLr(low_peel_1.func_0801BD04, 0x0801FB91);
    const pal_bank: u8 = @truncate(rt.r[0]);

    const raw_tile = mem.readU16(types.addr.unit_map_tile_base_table +% (@as(u32, pal_bank) +% 1) *% 0x32 +% (@as(u32, unit_type) << 1));
    const tile_base: u16 = @truncate((@as(u32, raw_tile) << 18) >> 16);

    const flipped = (unit_idx == 0 or unit_idx == 0x80);
    if (flipped) {
        mem.writeU16(bg_dst +% 0x0, tile_base +% 1 +% pal_base +% 0x400);
        mem.writeU16(bg_dst +% 0x2, tile_base +% pal_base +% 0x400);
    } else {
        mem.writeU16(bg_dst +% 0x0, tile_base +% pal_base);
        mem.writeU16(bg_dst +% 0x2, tile_base +% 1 +% pal_base);
    }

    const can_transport = unit.canArmyTransportUnitNative(unit_type, @truncate(army_slot +% 1));
    const bl_tile: u16 = if (can_transport)
        pal_base +% 0x75
    else if (cargo_flag != 0)
        pal_base +% 0x72
    else if (facing_or_flag != 0)
        pal_base +% 0x73
    else if (submerged != 0)
        pal_base +% 0x74
    else if (flipped)
        tile_base +% 3 +% pal_base +% 0x400
    else
        tile_base +% 2 +% pal_base;
    mem.writeU16(bg_dst +% 0x40, bl_tile);

    const ent = mem.entitySlotAddr(mem.entityTableBase(), army_slot +% 1);
    const ally_vis = (mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0;
    const br_tile: u16 = if (ally_vis or show_hp != 0) blk: {
        const hp_off = mem.readI16(types.addr.unit_cargo_sub_tile_table +% (@as(u32, hp_disp) << 1));
        if (hp_off < 0) {
            break :blk if (flipped) tile_base +% 2 +% pal_base +% 0x400 else tile_base +% 3 +% pal_base;
        }
        break :blk @as(u16, @bitCast(hp_off)) +% pal_base +% 0x68;
    } else pal_base +% 0x76;
    mem.writeU16(bg_dst +% 0x42, br_tile);
}

/// Write a 2x2 unit meta-tile to BG buffer `r0` (`0x0801FB14`).
pub fn drawUnitMapMetaTile() callconv(.c) void {
    if (!abi.enter(0x0801FB14)) return;
    if (comptime hal.config.is_native) {
        drawUnitMapMetaTileNative(
            rt.r[0],
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
            @truncate(mem.readU32(rt.r[13] +% 0x0)),
            @truncate(mem.readU32(rt.r[13] +% 0x4)),
            @truncate(mem.readU32(rt.r[13] +% 0x8)),
            @truncate(mem.readU32(rt.r[13] +% 0xC)),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(38);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x14;
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x34);
            rt.r[4] = abi.read32(rt.r[13] +% 0x38);
            rt.r[5] = abi.read32(rt.r[13] +% 0x3C);
            rt.r[6] = abi.read32(rt.r[13] +% 0x40);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[1]);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[1], rt.r[2] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            rt.r[9] = rt.r[3];
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[0]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            abi.write32(rt.r[13] +% 0x8, rt.r[4]);
            abi.setRegNz(&rt.r[5], rt.r[5] << 16);
            abi.setRegNz(&rt.r[5], rt.r[5] >> 16);
            abi.write32(rt.r[13] +% 0xC, rt.r[5]);
            abi.setRegNz(&rt.r[6], rt.r[6] << 24);
            abi.setRegNz(&rt.r[6], rt.r[6] >> 24);
            abi.write32(rt.r[13] +% 0x10, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuSub(null, rt.r[8], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0801FBE8);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 22);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0801FB68);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[0] = abi.read32(0x0801FB6C);
            continue :blk 3;
        },3 => {
            abi.fetches(6);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 4;
        },4 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            rt.r[9] = rt.r[0];
            continue :blk 5;
        },5 => {
            abi.fetches(7);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[1] >> 6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            if (!abi.call(low_peel_1.func_0801BD04, 0x0801FB91)) return;
            continue :blk 6;
        },6 => {
            abi.fetches(19);
            rt.r[3] = abi.read32(0x0801FBEC);
            rt.r[1] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[1] << 1);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0x32);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[1]);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[2] << 18);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[10] = rt.r[4];
            rt.r[2] = rt.r[8];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x80, true);
            if (!rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },8 => {
            abi.fetches(19);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[1], 0x80);
            abi.setRegNz(&rt.r[1], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FBF0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(unit.canArmyTransportUnit, 0x0801FBD9)) return;
            continue :blk 10;
        },9 => {
            abi.fetches(14);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[5], true);
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            abi.write16(rt.r[7] +% 0x2, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FCA8);
            rt.r[1] = abi.read16(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[10];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            if (!abi.call(unit.canArmyTransportUnit, 0x0801FC99)) return;
            continue :blk 11;
        },10 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },12 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x75, true);
            continue :blk 16;
        },13 => {
            abi.fetches(5);
            rt.r[2] = rt.r[9];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 18;
            }
            continue :blk 17;
        },14 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x75, true);
            continue :blk 19;
        },15 => {
            abi.fetches(5);
            rt.r[0] = rt.r[9];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },16 => {
            abi.fetches(15);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FC58);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },17 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            continue :blk 16;
        },18 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },19 => {
            abi.fetches(9);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0801FD10);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[1] = rt.r[10];
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            continue :blk 26;
        },20 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x72, true);
            continue :blk 19;
        },21 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0x4);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 28;
            }
            continue :blk 27;
        },22 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 29;
        },23 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801FC7C);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },24 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x73, true);
            continue :blk 16;
        },25 => {
            abi.fetches(5);
            rt.r[1] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },26 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x2);
            continue :blk 34;
        },27 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x73, true);
            continue :blk 19;
        },28 => {
            abi.fetches(5);
            rt.r[2] = abi.read32(rt.r[13] +% 0xC);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },29 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            continue :blk 37;
        },30 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            continue :blk 37;
        },31 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x68, true);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            continue :blk 37;
        },32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            continue :blk 16;
        },33 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            continue :blk 16;
        },34 => {
            abi.fetches(3);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            continue :blk 38;
        },35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x74, true);
            continue :blk 19;
        },36 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x40, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            continue :blk 19;
        },37 => {
            abi.fetches(11);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },38 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 39;
        },39 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[13] +% 0x10);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 40;
            }
            continue :blk 41;
        },40 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x0801FD30);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 42;
        },41 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x76, true);
            continue :blk 37;
        },42 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x42, true);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x3, true);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            continue :blk 37;
        },
        else => unreachable,
    }
}

inline fn clearMapTile2x2Native(x: u16, y: u16) void {
    const cam = mem.readCameraState();
    const cell_off = wrappedTilemapByteOffset(x, y, cam.cam_x, cam.cam_y);
    writeMetaTile2x2(types.addr.bg_tilemap_buffer +% cell_off, blank_tile_entry, blank_tile_entry, blank_tile_entry, blank_tile_entry);
}

/// Draw or clear the map unit 2x2 meta-tile at `(x, y)` in BG tilemap buffer (`0x0801FDE8`).
pub fn drawMapUnitAtTileNative(x: u16, y: u16) void {
    const ws = mem.cameraStateAddr();
    const height = mem.readU16(ws +% 2);
    if (y >= height) {
        clearMapTile2x2Native(x, y);
        return;
    }

    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, y));
    const cell = @as(u32, row_off) +% x;
    const unit_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    if (unit_idx == 0) {
        clearMapTile2x2Native(x, y);
        return;
    }

    if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
        clearMapTile2x2Native(x, y);
        return;
    }

    rt.r[0] = unit_idx;
    _ = callAbiPreservingLr(battle.func_08023D2C, 0x0801FE2F);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        clearMapTile2x2Native(x, y);
        return;
    }

    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_spotted_mask) != 0) {
        clearMapTile2x2Native(x, y);
        return;
    }

    const army_or_acted: u16 = if ((status & types.UnitRecord.status_acted_mask) != 0) 0x100 else (unit_idx & 0xC0);
    const hp_val = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "hp_flags")) & 0x7F;
    const hp_disp: u16 = if (hp_val == 0) 0 else @truncate(@as(u32, @bitCast(@divTrunc(@as(i32, hp_val) - 1, 10) + 1)));

    const cam_x = mem.readU16(ws +% 0xC);
    const cam_y = mem.readU16(ws +% 0xE);
    const bg_dst = types.addr.bg_tilemap_buffer +% wrappedTilemapByteOffset(x, y, cam_x, cam_y);
    const unit_type = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type"));
    const has_cargo: u8 = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_b")) | mem.readU8(uptr +% @offsetOf(types.UnitRecord, "cargo_a"));
    const facing_or_flag: u8 = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "state_flags")) >> 3;
    const submerged: u16 = status & types.UnitRecord.status_submerged_mask;

    const ent = mem.entitySlotAddr(mem.entityTableBase(), (unit_idx >> 6) +% 1);
    const active_flag = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
    const co_enabled = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.co_enabled_off) != 0;
    const co_off = types.CoPower.coOffset(mem.readU8(ent +% @offsetOf(types.UnitEntity, "co_id")), co_enabled);
    const show_hp = mem.readU8(types.addr.co_data_table +% (@as(u32, active_flag) << 7) +% co_off +% types.CoPower.show_enemy_hp_off);

    drawUnitMapMetaTileNative(bg_dst, unit_type, army_or_acted, has_cargo, facing_or_flag, hp_disp, submerged, show_hp);
}

/// Draw or clear unit meta-tile at `(u16(r0), u16(r1))` (`0x0801FDE8`).
pub fn drawMapUnitAtTile() callconv(.c) void {
    if (!abi.enter(0x0801FDE8)) return;
    if (comptime hal.config.is_native) {
        drawMapUnitAtTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[13] -%= 0x14;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 1;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0801FE58);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (rt.CPU_C) {
                continue :blk 3;
            }
            continue :blk 2;
        },2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[3] = abi.read32(0x0801FE5C);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[6], true);
            rt.r[3] = abi.read32(0x0801FE60);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[5] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[5], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(clearMapMetaTile2x2, 0x0801FE55)) return;
            continue :blk 5;
        },4 => {
            abi.fetches(8);
            rt.r[3] = abi.read32(0x0801FE64);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(3);
            continue :blk 7;
        },6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            if (!abi.call(battle.func_08023D2C, 0x0801FE2F)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(9);
            rt.r[13] +%= 0x14;
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(14);
            rt.r[0] = abi.read32(0x0801FE68);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[5] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.r[9] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 3;
        },10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 11;
        },11 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 1);
            continue :blk 13;
        },12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[3], 0xC0);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[5]);
            continue :blk 13;
        },13 => {
            abi.fetches(25);
            rt.r[0] = abi.read32(0x0801FEC4);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[2] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[7], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0801FEC8);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[4] +% 0x4);
            abi.setRegNz(&rt.r[0], 0x7F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 15;
            }
            continue :blk 14;
        },14 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[1] << 25);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 25);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[1], 0xA);
            abi.write32(rt.r[13] +% 0x10, rt.r[3]);
            if (!bios.divSwiCall(0x0801FEBB)) return;
            continue :blk 16;
        },15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x0);
            continue :blk 17;
        },16 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.r[3] = abi.read32(rt.r[13] +% 0x10);
            continue :blk 17;
        },17 => {
            abi.fetches(25);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            abi.setRegNz(&rt.r[0], rt.r[7] << 6);
            rt.r[1] = abi.read32(0x0801FF34);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[12] = rt.r[2];
            rt.r[0] = abi.read32(0x0801FF38);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.r[8] = rt.r[0];
            rt.r[7] = abi.read8(rt.r[4] +% 0x8);
            rt.r[0] = abi.read8(rt.r[4] +% 0x7);
            abi.setRegNz(&rt.r[7], rt.r[7] | rt.r[0]);
            rt.r[1] = abi.read8(rt.r[4] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[1] >> 3);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.write32(rt.r[13] +% 0x4, rt.r[6]);
            abi.setRegNz(&rt.r[0], 0x20);
            continue :blk 18;
        },18 => {
            abi.fetches(8);
            rt.r[4] = abi.read8(rt.r[4] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[4]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.r[6] = abi.read32(0x0801FF3C);
            continue :blk 19;
        },19 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[2], rt.r[5] >> 6);
            rt.r[0] = abi.read32(0x0801FF40);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[0], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x68, true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x1E);
            abi.setRegNz(&rt.r[4], rt.r[0] << 7);
            rt.r[0] = abi.read32(0x0801FF44);
            rt.r[0] = abi.read8(rt.r[0] +% 0x8);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },20 => {
            abi.fetches(10);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1D);
            abi.setRegNz(&rt.r[0], rt.r[1] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            continue :blk 22;
        },21 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x92);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[1], true);
            continue :blk 22;
        },22 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x24, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.write32(rt.r[13] +% 0xC, rt.r[0]);
            rt.r[0] = rt.r[12];
            rt.r[1] = rt.r[8];
            rt.cpuAdd(&rt.r[2], rt.r[3], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[7], 0x0, true);
            if (!abi.call(drawUnitMapMetaTile, 0x0801FF63)) return;
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Draw or clear the 2x2 unit status overlay (ammo/fuel low warning) at `(tile_x, tile_y)` in `addr.bg_overlay_tilemap_buf` (`0x0802000C`).
pub fn drawViewportOverlayTileNative(tile_x: i16, tile_y: i16) void {
    const tx: u16 = @bitCast(tile_x);
    const ty: u16 = @bitCast(tile_y);
    const ws = mem.cameraStateAddr();
    if (ty >= mem.readU16(ws +% types.CameraState.height_off)) return;

    const cam_x = mem.readU16(ws +% 0xC);
    const cam_y = mem.readU16(ws +% 0xE);
    const dst = types.addr.bg_overlay_tilemap_buf +% wrappedTilemapByteOffset(tx, ty, cam_x, cam_y);
    const clear_overlay = struct {
        inline fn f(base: u32) void {
            writeMetaTile2x2(base, 0x033F, 0x033F, 0x033F, 0x033F);
        }
    }.f;

    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, ty));
    const cell = @as(u32, row_off) +% tx;
    const unit_idx = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    if (unit_idx == 0) {
        clear_overlay(dst);
        return;
    }

    if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell) == 0) {
        clear_overlay(dst);
        return;
    }

    rt.r[0] = unit_idx;
    _ = callAbiPreservingLr(battle.func_08023D2C, 0x0802006F);
    if (@as(u8, @truncate(rt.r[0])) == 0) {
        clear_overlay(dst);
        return;
    }

    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
    if ((status & types.UnitRecord.status_spotted_mask) != 0) {
        clear_overlay(dst);
        return;
    }

    mem.writeU16(dst +% 0x00, 0x033F);
    var low_flags: u16 = 0;
    const unit_type = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type"));
    const stats = types.UnitStats.entryAddr(unit_type);
    const max_ammo = mem.readU8(stats +% types.UnitStats.max_ammo_off);
    if (max_ammo != 0) {
        const ammo = types.UnitRecord.primaryAmmo(mem.readU16(uptr +% 4));
        if (ammo <= @divTrunc(@as(i32, max_ammo), 3)) {
            low_flags = 1;
        }
    }
    const max_fuel = mem.readU8(stats +% types.UnitStats.max_fuel_off);
    if (max_fuel != 0) {
        const fuel = types.UnitRecord.fuelValue(mem.readU8(uptr +% 6));
        if (fuel <= @divTrunc(@as(i32, max_fuel), 3)) {
            low_flags +%= 2;
        }
    }
    mem.writeU16(dst +% 0x02, if (low_flags == 0) 0x033F else (0xA32C +% low_flags));
    mem.writeU16(dst +% 0x40, 0x033F);
    mem.writeU16(dst +% 0x42, 0x033F);
}

/// Draw or clear the unit status overlay tile at `(i16(r0), i16(r1))` (`0x0802000C`).
pub fn drawViewportOverlayTile() callconv(.c) void {
    if (!abi.enter(0x0802000C)) return;
    if (comptime hal.config.is_native) {
        drawViewportOverlayTileNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(15);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x08020098);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if (!rt.CPU_C) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(27);
            rt.r[1] = abi.read16(rt.r[2] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[7], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[9] = rt.r[0];
            rt.r[3] = abi.read16(rt.r[2] +% 0xE);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[5] << 1);
            rt.r[4] = abi.read32(0x0802009C);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[7], true);
            rt.r[3] = abi.read32(0x080200A0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(3);
            continue :blk 5;
        },3 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080200A4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[4], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 6;
        },4 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(func_0801FFB8, 0x08020095)) return;
            continue :blk 7;
        },5 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[4], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.r[4] >> 16);
            if (!abi.call(battle.func_08023D2C, 0x0802006F)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(3);
            continue :blk 5;
        },8 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[4], 16));
            continue :blk 10;
        },10 => {
            abi.fetches(13);
            rt.r[0] = abi.read32(0x080200A8);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], 0x4);
            rt.r[2] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 4;
        },11 => {
            abi.fetches(27);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.r[3] = rt.r[9];
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.r[2] >> 15);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08020138);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[4] = abi.read32(0x0802013C);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[6], 0x0);
            rt.r[1] = abi.read32(0x08020140);
            rt.r[4] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[4] << 3);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            rt.r[8] = rt.r[3];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 13;
            }
            continue :blk 12;
        },12 => {
            abi.fetches(9);
            rt.r[0] = abi.read16(rt.r[5] +% 0x4);
            abi.setRegNz(&rt.r[4], rt.r[0] << 21);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 28);
            rt.r[0] = abi.read8(rt.r[1] +% 0xD);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!bios.divSwiCall(0x080200ED)) return;
            continue :blk 14;
        },13 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08020140);
            rt.r[2] = abi.read8(rt.r[5] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[2] << 3);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            continue :blk 15;
        },14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 16;
        },15 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[1], rt.r[1] << 4);
            continue :blk 17;
        },16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[6], 0x1);
            continue :blk 13;
        },17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            continue :blk 18;
        },18 => {
            abi.fetches(3);
            rt.r[0] = abi.read8(rt.r[1] +% 0x12);
            continue :blk 19;
        },19 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },20 => {
            abi.fetches(5);
            rt.r[5] = abi.read8(rt.r[5] +% 0x6);
            abi.setRegNz(&rt.r[4], rt.r[5] << 25);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 25);
            continue :blk 22;
        },21 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 24;
            }
            continue :blk 23;
        },22 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[1], 0x3);
            if (!bios.divSwiCall(0x08020111)) return;
            continue :blk 25;
        },23 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 15);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[4] >> 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08020144);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read32(0x08020148);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[3], true);
            continue :blk 26;
        },24 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[7] >> 15);
            rt.r[4] = rt.r[8];
            abi.setRegNz(&rt.r[1], rt.r[4] >> 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x08020184);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[2] = abi.read32(0x08020188);
            rt.cpuAdd(&rt.r[1], rt.r[2], 0x0, true);
            continue :blk 26;
        },25 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 27;
        },26 => {
            abi.fetches(15);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.setRegNz(&rt.r[1], rt.r[7] >> 15);
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] >> 10);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(0x0802018C);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[4] = abi.read32(0x08020188);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[3]));
            continue :blk 5;
        },27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[3], 0x80);
            abi.setRegNz(&rt.r[3], rt.r[3] << 10);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            continue :blk 21;
        },
        else => unreachable,
    }
}

/// Copy an 11-tile vertical column (`dy = 0..10`) of 2x2 terrain tiles from `terrain_tilemap_lut_rom` into `ai_map_overlay_buf` with `0x4000` fog bank when shrouded (`0x080214CC`).
pub fn drawOverlayTerrainRowStripNative(dst_x: u16, dst_y: u16, map_x: u16, map_y: u16) void {
    const col_base = types.addr.ai_map_overlay_buf +% (@as(u32, dst_x & 0xF) << 2);
    var row_off_idx: u32 = @as(u32, dst_y & 0xF) << 6;
    const ws = mem.cameraStateAddr();
    var dy: u16 = 0;
    while (dy <= 10) : (dy += 1) {
        const map_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, map_y +% dy));
        const cell = @as(u32, map_row) +% map_x;
        const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell);
        const fog_bank: u16 = if (fog == 0) 0x4000 else 0;
        const terrain = mem.readU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell));
        const lut_entry = types.addr.terrain_tilemap_lut_rom +% (@as(u32, terrain) << 3);
        const dst = col_base +% (row_off_idx << 1);
        writeMetaTile2x2(
            dst,
            mem.readU16(lut_entry +% 0) +% fog_bank,
            mem.readU16(lut_entry +% 4) +% fog_bank,
            mem.readU16(lut_entry +% 2) +% fog_bank,
            mem.readU16(lut_entry +% 6) +% fog_bank,
        );
        row_off_idx = (row_off_idx +% 0x40) & 0x3FF;
    }
}

/// Copy an 11-tile vertical column of 2x2 terrain tiles into `ai_map_overlay_buf` (`0x080214CC`).
pub fn drawOverlayTerrainRowStrip() callconv(.c) void {
    if (!abi.enter(0x080214CC)) return;
    if (comptime hal.config.is_native) {
        drawOverlayTerrainRowStripNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(28);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[3]);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[7], rt.r[1] << 6);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x08021584);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x08021588);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.r[8] = rt.r[2];
            continue :blk 1;
        },1 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x0802158C);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.r[0] +%= rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[2] = abi.read32(0x08021590);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x08021594);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },2 => {
            abi.fetches(52);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x08021598);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x0802159C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            continue :blk 4;
        },3 => {
            abi.fetches(47);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x08021624);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x08021628);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 4;
        },4 => {
            abi.fetches(14);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x40, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 22);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 22);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(3);
            continue :blk 1;
        },6 => {
            abi.fetches(10);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Copy a 16-tile horizontal row (`dx = 0..15`) of 2x2 terrain tiles from `terrain_tilemap_lut_rom` into `ai_map_overlay_buf` with `0x4000` fog bank when shrouded (`0x0802162C`).
pub fn drawOverlayTerrainColStripNative(dst_x: u16, dst_y: u16, map_x: u16, map_y: u16) void {
    const row_base = types.addr.ai_map_overlay_buf +% (@as(u32, dst_y & 0xF) << 7);
    var col_half_idx: u32 = @as(u32, dst_x & 0xF) << 1;
    const ws = mem.cameraStateAddr();
    var dx: u16 = 0;
    while (dx <= 15) : (dx += 1) {
        const map_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, map_y));
        const cell = @as(u32, map_row) +% @as(u32, map_x +% dx);
        const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell);
        const fog_bank: u16 = if (fog == 0) 0x4000 else 0;
        const terrain = mem.readU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell));
        const lut_entry = types.addr.terrain_tilemap_lut_rom +% (@as(u32, terrain) << 3);
        const dst = row_base +% (col_half_idx << 1);
        writeMetaTile2x2(
            dst,
            mem.readU16(lut_entry +% 0) +% fog_bank,
            mem.readU16(lut_entry +% 4) +% fog_bank,
            mem.readU16(lut_entry +% 2) +% fog_bank,
            mem.readU16(lut_entry +% 6) +% fog_bank,
        );
        col_half_idx = (col_half_idx +% 2) & 0x1E;
    }
}

/// Copy a 16-tile horizontal row of 2x2 terrain tiles into `ai_map_overlay_buf` (`0x0802162C`).
pub fn drawOverlayTerrainColStrip() callconv(.c) void {
    if (!abi.enter(0x0802162C)) return;
    if (comptime hal.config.is_native) {
        drawOverlayTerrainColStripNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            abi.setRegNz(&rt.r[2], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            abi.setRegNz(&rt.r[7], rt.r[0] << 1);
            continue :blk 1;
        },1 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[2]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 7);
            rt.r[0] = abi.read32(0x080216E8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[9] = rt.r[0];
            rt.r[1] = abi.read32(0x080216EC);
            rt.r[12] = rt.r[1];
            abi.setRegNz(&rt.r[2], 0x80);
            abi.setRegNz(&rt.r[2], rt.r[2] << 7);
            rt.r[8] = rt.r[2];
            continue :blk 2;
        },2 => {
            abi.fetches(19);
            rt.r[0] = abi.read32(0x080216F0);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.r[2] = abi.read32(0x080216F4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], rt.r[1], true);
            rt.r[6] = abi.read32(rt.r[13] +% 0x0);
            rt.r[6] +%= rt.r[9];
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[6], true);
            rt.r[2] = abi.read32(0x080216F8);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(52);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x080216FC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x08021700);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.r[0] +%= rt.r[8];
            continue :blk 5;
        },4 => {
            abi.fetches(47);
            abi.setRegNz(&rt.r[2], rt.r[7] << 1);
            rt.r[2] +%= rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[1] = abi.read32(0x0802178C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[0] +%= rt.r[12];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[4], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0x40, true);
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[4] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x42, true);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[6], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read16(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[3] << 3);
            rt.r[1] = abi.read32(0x08021790);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            continue :blk 5;
        },5 => {
            abi.fetches(16);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x2, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], 0xF8);
            abi.setRegNz(&rt.r[1], rt.r[1] << 13);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[7], rt.r[1] >> 16);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[9] = rt.r[0];
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 7;
            }
            continue :blk 6;
        },6 => {
            abi.fetches(3);
            continue :blk 2;
        },7 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Redraw a 16-tile horizontal row (`dx = 0..15`) of units and status overlays at `(start_x + dx, tile_y)` (`0x08021794`).
pub fn redrawViewportRowStripNative(start_x: i16, tile_y: i16) void {
    const sx: u16 = @bitCast(start_x);
    var dx: u16 = 0;
    while (dx <= 15) : (dx += 1) {
        const tx = sx +% dx;
        drawMapUnitAtTileNative(tx, @bitCast(tile_y));
        drawViewportOverlayTileNative(@bitCast(tx), tile_y);
    }
}

/// Redraw a 16-tile horizontal row of units and overlays from `(r2=start_x, r3=tile_y)` (`0x08021794`).
pub fn redrawViewportRowStrip() callconv(.c) void {
    if (!abi.enter(0x08021794)) return;
    if (comptime hal.config.is_native) {
        redrawViewportRowStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[6], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(drawMapUnitAtTile, 0x080217AF)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            if (!abi.call(drawViewportOverlayTile, 0x080217B7)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Redraw an 11-tile vertical column (`dy = 0..10`) of units and status overlays at `(tile_x, start_y + dy)` (`0x080217C8`).
pub fn redrawViewportColStripNative(tile_x: i16, start_y: i16) void {
    const sy: u16 = @bitCast(start_y);
    var dy: u16 = 0;
    while (dy <= 10) : (dy += 1) {
        const ty = sy +% dy;
        drawMapUnitAtTileNative(@bitCast(tile_x), ty);
        drawViewportOverlayTileNative(tile_x, @bitCast(ty));
    }
}

/// Redraw an 11-tile vertical column of units and overlays from `(r2=tile_x, r3=start_y)` (`0x080217C8`).
pub fn redrawViewportColStrip() callconv(.c) void {
    if (!abi.enter(0x080217C8)) return;
    if (comptime hal.config.is_native) {
        redrawViewportColStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[7], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(9);
            rt.cpuAdd(&rt.r[4], rt.r[7], rt.r[5], true);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.r[4] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(drawMapUnitAtTile, 0x080217E3)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(drawViewportOverlayTile, 0x080217EB)) return;
            continue :blk 3;
        },
        3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 4;
        },
        4 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Update a 16-tile horizontal row (`dx = 0..15`) of BG2 reachability highlight tiles at `(start_x + dx, tile_y)` (`0x080217FC`).
pub fn updateReachabilityRowStripNative(start_x: i16, tile_y: i16) void {
    const sx: u16 = @bitCast(start_x);
    var dx: u16 = 0;
    while (dx <= 15) : (dx += 1) {
        updateReachabilityHighlightTileNative(sx +% dx, @bitCast(tile_y));
    }
}

/// Update a 16-tile horizontal row of BG2 reachability tiles from `(r2=start_x, r3=tile_y)` (`0x080217FC`).
pub fn updateReachabilityRowStrip() callconv(.c) void {
    if (!abi.enter(0x080217FC)) return;
    if (comptime hal.config.is_native) {
        updateReachabilityRowStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[5], 0x0, true);
            if (!abi.call(updateReachabilityHighlightTile, 0x08021815)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Update an 11-tile vertical column (`dy = 0..10`) of BG2 reachability highlight tiles at `(tile_x, start_y + dy)` (`0x08021824`).
pub fn updateReachabilityColStripNative(tile_x: i16, start_y: i16) void {
    const sy: u16 = @bitCast(start_y);
    var dy: u16 = 0;
    while (dy <= 10) : (dy += 1) {
        updateReachabilityHighlightTileNative(@bitCast(tile_x), sy +% dy);
    }
}

/// Update an 11-tile vertical column of BG2 reachability tiles from `(r2=tile_x, r3=start_y)` (`0x08021824`).
pub fn updateReachabilityColStrip() callconv(.c) void {
    if (!abi.enter(0x08021824)) return;
    if (comptime hal.config.is_native) {
        updateReachabilityColStripNative(@bitCast(@as(u16, @truncate(rt.r[2]))), @bitCast(@as(u16, @truncate(rt.r[3]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[5], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 1;
        },
        1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[4], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[6], 0x0, true);
            if (!abi.call(updateReachabilityHighlightTile, 0x0802183D)) return;
            continue :blk 2;
        },
        2 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 3;
        },
        3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Redraw a left scroll column strip (terrain, units/overlays, and reachability if visible) (`0x0802184C`).
pub fn redrawScrollColLeftNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainRowStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportColStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityColStripNative(map_x, map_y);
    }
}

/// Redraw a left scroll column strip from `(r0..r3)` (`0x0802184C`).
pub fn redrawScrollColLeft() callconv(.c) void {
    if (!abi.enter(0x0802184C)) return;
    if (comptime hal.config.is_native) {
        redrawScrollColLeftNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainRowStrip, 0x0802186B)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportColStrip, 0x08021877)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021890);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityColStrip, 0x0802188B)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Redraw a right scroll column strip (terrain, units/overlays, and reachability if visible) (`0x08021894`).
pub fn redrawScrollColRightNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainRowStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportColStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityColStripNative(map_x, map_y);
    }
}

/// Redraw a right scroll column strip from `(r0..r3)` (`0x08021894`).
pub fn redrawScrollColRight() callconv(.c) void {
    if (!abi.enter(0x08021894)) return;
    if (comptime hal.config.is_native) {
        redrawScrollColRightNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainRowStrip, 0x080218B3)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportColStrip, 0x080218BF)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x080218D8);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityColStrip, 0x080218D3)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Redraw a top scroll row strip (terrain, units/overlays, and reachability if visible) (`0x080218DC`).
pub fn redrawScrollRowTopNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainColStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportRowStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityRowStripNative(map_x, map_y);
    }
}

/// Redraw a top scroll row strip from `(r0..r3)` (`0x080218DC`).
pub fn redrawScrollRowTop() callconv(.c) void {
    if (!abi.enter(0x080218DC)) return;
    if (comptime hal.config.is_native) {
        redrawScrollRowTopNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainColStrip, 0x080218FB)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportRowStrip, 0x08021907)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021920);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityRowStrip, 0x0802191B)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Redraw a bottom scroll row strip (terrain, units/overlays, and reachability if visible) (`0x08021924`).
pub fn redrawScrollRowBottomNative(dst_x: i16, dst_y: i16, map_x: i16, map_y: i16) void {
    drawOverlayTerrainColStripNative(@bitCast(dst_x), @bitCast(dst_y), @bitCast(map_x), @bitCast(map_y));
    redrawViewportRowStripNative(map_x, map_y);
    if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
        updateReachabilityRowStripNative(map_x, map_y);
    }
}

/// Redraw a bottom scroll row strip from `(r0..r3)` (`0x08021924`).
pub fn redrawScrollRowBottom() callconv(.c) void {
    if (!abi.enter(0x08021924)) return;
    if (comptime hal.config.is_native) {
        redrawScrollRowBottomNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
            @bitCast(@as(u16, @truncate(rt.r[3]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(17);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[5], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[4], rt.r[3] >> 16);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(drawOverlayTerrainColStrip, 0x08021943)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(redrawViewportRowStrip, 0x0802194F)) return;
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021968);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            if (!abi.call(updateReachabilityRowStrip, 0x08021963)) return;
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Detect 16px camera tile boundary crossings, redraw incoming edge strips, mark BG layers dirty, and sync `prev_cam_px_x/y` (`0x0802196C`).
pub fn syncCameraScrollStripsNative() void {
    const ws = mem.cameraStateAddr();
    const cam_px_x: i32 = mem.readI16(ws +% types.CameraState.cam_px_x_off);
    const prev_px_x: i32 = mem.readI16(ws +% types.CameraState.prev_cam_px_x_off);
    var sync_x = false;
    if (cam_px_x < prev_px_x) {
        if ((cam_px_x >> 4) != (prev_px_x >> 4)) sync_x = true;
    } else if (cam_px_x > prev_px_x) {
        const prev_hi = mem.readI16(ws +% types.CameraState.prev_cam_px_x_off);
        if ((cam_px_x >> 4) != ((@as(i32, prev_hi) - 1) >> 4)) sync_x = true;
    }

    if (sync_x) {
        const ws_x = mem.cameraStateAddr();
        const cur_px_x: i32 = mem.readI16(ws_x +% types.CameraState.cam_px_x_off);
        const cur_prev_x: i32 = mem.readI16(ws_x +% types.CameraState.prev_cam_px_x_off);
        const cam_py: i32 = mem.readI16(ws_x +% types.CameraState.cam_px_y_off) >> 4;
        const cam_tx: i32 = mem.readU16(ws_x +% 0xC);
        const cam_ty: i32 = mem.readU16(ws_x +% 0xE);
        if (cur_px_x < cur_prev_x) {
            const map_x: i32 = cur_px_x >> 4;
            redrawScrollColLeftNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py))))),
            );
            _ = callAbiPreservingLr(low_peel_1.func_08011814, 0x08021A03);
            _ = callAbiPreservingLr(low_peel_1.func_08011824, 0x08021A07);
            _ = callAbiPreservingLr(low_peel_1.func_08011834, 0x08021A0B);
            if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
                _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08021A17);
            }
        } else {
            const map_x: i32 = (cur_px_x >> 4) +% 0xF;
            redrawScrollColRightNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_x))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_py))))),
            );
            _ = callAbiPreservingLr(low_peel_1.func_08011814, 0x08021A03);
            _ = callAbiPreservingLr(low_peel_1.func_08011824, 0x08021A07);
            _ = callAbiPreservingLr(low_peel_1.func_08011834, 0x08021A0B);
            if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
                _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08021A17);
            }
        }
    }

    const ws_y0 = mem.cameraStateAddr();
    const cam_px_y: i32 = mem.readI16(ws_y0 +% types.CameraState.cam_px_y_off);
    const prev_px_y: i32 = mem.readI16(ws_y0 +% types.CameraState.prev_cam_px_y_off);
    var sync_y = false;
    if (cam_px_y < prev_px_y) {
        if ((cam_px_y >> 4) != (prev_px_y >> 4)) sync_y = true;
    } else if (cam_px_y > prev_px_y) {
        const prev_hi_y = mem.readI16(ws_y0 +% types.CameraState.prev_cam_px_y_off);
        if ((cam_px_y >> 4) != ((@as(i32, prev_hi_y) - 1) >> 4)) sync_y = true;
    }

    if (sync_y) {
        const ws_y = mem.cameraStateAddr();
        const cur_px_y: i32 = mem.readI16(ws_y +% types.CameraState.cam_px_y_off);
        const cur_prev_y: i32 = mem.readI16(ws_y +% types.CameraState.prev_cam_px_y_off);
        const cam_px: i32 = mem.readI16(ws_y +% types.CameraState.cam_px_x_off) >> 4;
        const cam_tx: i32 = mem.readU16(ws_y +% 0xC);
        const cam_ty: i32 = mem.readU16(ws_y +% 0xE);
        if (cur_px_y < cur_prev_y) {
            const map_y: i32 = cur_px_y >> 4;
            redrawScrollRowTopNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y))))),
            );
        } else {
            const map_y: i32 = (cur_px_y >> 4) +% 0xA;
            redrawScrollRowBottomNative(
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px -% cam_tx))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y -% cam_ty))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(cam_px))))),
                @bitCast(@as(u16, @truncate(@as(u32, @bitCast(map_y))))),
            );
        }
        _ = callAbiPreservingLr(low_peel_1.func_08011814, 0x08021AAF);
        _ = callAbiPreservingLr(low_peel_1.func_08011824, 0x08021AB3);
        _ = callAbiPreservingLr(low_peel_1.func_08011834, 0x08021AB7);
        if (mem.readU8(types.addr.reachability_visible_flag) == 1) {
            _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x08021AC3);
        }
    }

    const ws_end = mem.cameraStateAddr();
    mem.writeU16(ws_end +% types.CameraState.prev_cam_px_x_off, mem.readU16(ws_end +% types.CameraState.cam_px_x_off));
    mem.writeU16(ws_end +% types.CameraState.prev_cam_px_y_off, mem.readU16(ws_end +% types.CameraState.cam_px_y_off));
}

/// Sync camera scroll strip tilemaps on 16px boundary crossings (`0x0802196C`).
pub fn syncCameraScrollStrips() callconv(.c) void {
    if (!abi.enter(0x0802196C)) return;
    if (comptime hal.config.is_native) {
        syncCameraScrollStripsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x080219D4);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read16(rt.r[3] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 5;
            }
            continue :blk 1;
        },3 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[2], 0x8);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08021A80);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[3] +% 0x6);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.asrConst(rt.r[2], 16));
            rt.r[1] = abi.read16(rt.r[3] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x080219D4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[3] << 16);
            rt.r[4] = abi.read16(rt.r[1] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[5], rt.r[4], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },8 => {
            abi.fetches(20);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[4] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollColLeft, 0x080219D1)) return;
            continue :blk 13;
        },9 => {
            abi.fetches(21);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0xF, true);
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[4] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollColRight, 0x080219FF)) return;
            continue :blk 14;
        },10 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08021A80);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[3], rt.r[4] << 16);
            rt.r[2] = abi.read16(rt.r[1] +% 0xA);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 16;
            }
            continue :blk 15;
        },11 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[2], 20));
            abi.setRegNz(&rt.r[2], 0xA);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[2]));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 10;
        },12 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(0x08021AD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read16(rt.r[0] +% 0x4);
            abi.write16(rt.r[0] +% 0x8, @truncate(rt.r[1]));
            rt.r[1] = abi.read16(rt.r[0] +% 0x6);
            abi.write16(rt.r[0] +% 0xA, @truncate(rt.r[1]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },13 => {
            abi.fetches(3);
            continue :blk 14;
        },14 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08021A03)) return;
            continue :blk 17;
        },15 => {
            abi.fetches(20);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[4] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.r[4] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollRowTop, 0x08021A79)) return;
            continue :blk 18;
        },16 => {
            abi.fetches(21);
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[2], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 20));
            rt.r[4] = abi.read16(rt.r[1] +% 0xC);
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[3], 20));
            rt.cpuAdd(&rt.r[3], rt.r[3], 0xA, true);
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            rt.cpuSub(&rt.r[1], rt.r[3], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            if (!abi.call(redrawScrollRowBottom, 0x08021AAB)) return;
            continue :blk 19;
        },17 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08021A07)) return;
            continue :blk 20;
        },18 => {
            abi.fetches(3);
            continue :blk 19;
        },19 => {
            abi.fetches(4);
            if (!hw.markBgDirtyCall(0x08021AAF)) return;
            continue :blk 21;
        },20 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x08021A0B)) return;
            continue :blk 22;
        },21 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011824, 0x08021AB3)) return;
            continue :blk 23;
        },22 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021A7C);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 24;
        },23 => {
            abi.fetches(4);
            if (!abi.call(low_peel_1.func_08011834, 0x08021AB7)) return;
            continue :blk 25;
        },24 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08021A17)) return;
            continue :blk 4;
        },25 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021AD4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 26;
        },26 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x08021AC3)) return;
            continue :blk 12;
        },
        else => unreachable,
    }
}

/// Toggle cursor tile graphic in VRAM (`0x0600_2E00`) between `cursor_tiles_frame_a` and `cursor_tiles_frame_b` (`0x08020260`).
pub fn animateTileCursorVramToggleNative() void {
    const frame = mem.readU32(types.addr.frame_gate_mask);
    if ((frame & 1) == 0) {
        rt.r[0] = types.addr.cursor_tiles_frame_a;
        rt.r[1] = types.addr.cursor_vram_dst;
        rt.r[2] = 0x80;
        _ = callAbiPreservingLr(dma.copyAutoAbi, 0x08020293);
    } else {
        rt.r[0] = types.addr.cursor_tiles_frame_b;
        rt.r[1] = types.addr.cursor_vram_dst;
        rt.r[2] = 0x80;
        _ = callAbiPreservingLr(dma.copyAutoAbi, 0x08020279);
    }
}

/// Toggle cursor tile graphic in VRAM on even/odd frame (`0x08020260`).
pub fn animateTileCursorVramToggle() callconv(.c) void {
    if (!abi.enter(0x08020260)) return;
    if (comptime hal.config.is_native) {
        animateTileCursorVramToggleNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(9);
            abi.pushLr();
            rt.r[0] = abi.read32(0x0802027C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020298);
            rt.r[1] = abi.read32(0x0802029C);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x08020293)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020280);
            rt.r[1] = abi.read32(0x08020284);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x08020279)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },4 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Update the cursor animation proc: stream cursor VRAM tiles (`step <= 7`) and cycle cursor palette (`0x080202C0`).
pub fn updateCursorAnimProcNative(proc_ptr: u32) void {
    const step = mem.readI16(proc_ptr +% types.ProcSlot.param_20_off);
    if (step <= 7) {
        rt.r[0] = (@as(u32, @bitCast(@as(i32, step))) << 7) +% types.addr.cursor_tiles_frame_a;
        rt.r[1] = types.addr.cursor_vram_dst;
        rt.r[2] = 0x80;
        _ = callAbiPreservingLr(dma.enqueueOrCopyVblank, 0x080202DB);
        mem.writeU16(proc_ptr +% types.ProcSlot.param_20_off, @bitCast(step +% 1));
    }

    const active_idx: i32 = mem.readI16(types.addr.active_proc_idx);
    const active_proc = types.addr.proc_table +% @as(u32, @bitCast((active_idx *% 3) << 5));
    const timer = mem.readI16(active_proc +% types.ProcSlot.timer_1e_off);
    const pal_idx = (mem.readU32(types.addr.frame_gate_mask) >> 2) % 0xF;
    if (timer == 0) {
        rt.r[0] = (pal_idx << 1) +% types.addr.cursor_pal_b;
        rt.r[1] = 0x81 << 1;
        rt.r[2] = 0x1E;
        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x08020315);
    } else {
        rt.r[0] = (pal_idx << 1) +% types.addr.cursor_pal_a;
        rt.r[1] = 0x81 << 1;
        rt.r[2] = 0x1E;
        _ = callAbiPreservingLr(dma.copyMaskedPaletteAndCommitB, 0x0802034D);
    }
}

/// Update cursor animation proc `r0` (`0x080202C0`).
pub fn updateCursorAnimProc() callconv(.c) void {
    if (!abi.enter(0x080202C0)) return;
    if (comptime hal.config.is_native) {
        updateCursorAnimProcNative(rt.r[0]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            pushRegs(&.{ 4, 14 });
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x20);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x7, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(14);
            rt.r[2] = abi.read32(0x08020320);
            rt.r[0] = abi.read32(0x08020324);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[0] +% rt.r[3]));
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 5);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[1], 0x1E);
            rt.r[0] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x08020318);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x0802031C);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.enqueueOrCopyAbiCall(0x080202DB)) return;
            continue :blk 5;
        },3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020328);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x08020305)) return;
            continue :blk 6;
        },4 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(0x08020354);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            if (!math.modUnsigned32Call(0x0802033D)) return;
            continue :blk 7;
        },5 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[4] +% 0x20);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[4] +% 0x20, @truncate(rt.r[0]));
            continue :blk 1;
        },6 => {
            abi.fetches(3);
            continue :blk 8;
        },7 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08020358);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x81);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x1E);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x0802034D)) return;
            continue :blk 9;
        },8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x0802032C);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x81);
            continue :blk 10;
        },9 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },10 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            abi.setRegNz(&rt.r[2], 0x1E);
            if (!abi.call(dma.copyMaskedPaletteAndCommitB, 0x08020315)) return;
            continue :blk 11;
        },11 => {
            abi.fetches(3);
            continue :blk 9;
        },
        else => unreachable,
    }
}

/// Draw the BG2 reachability overlay across the 16x11 viewport, mark display dirty, set `reachability_visible_flag = 1`, and spawn `cursor_anim_proc_script` (`0x08020380`).
pub fn showReachabilityOverlayNative(r0_unused: u32, r1_unused: u32, mode: u16) void {
    _ = r0_unused;
    _ = r1_unused;
    _ = callAbiPreservingLr(low_peel_3.func_08011910, 0x0802038B);
    var y: u16 = 0;
    while (y <= 10) : (y += 1) {
        var x: u16 = 0;
        while (x <= 15) : (x += 1) {
            const ws = mem.cameraStateAddr();
            const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
            const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
            const map_x: u16 = @truncate(@as(u32, @bitCast(@as(i32, x) +% ox)));
            const map_y: u16 = @truncate(@as(u32, @bitCast(@as(i32, y) +% oy)));
            updateReachabilityHighlightTileNative(map_x, map_y);
        }
    }
    _ = callAbiPreservingLr(low_peel_1.func_08011804, 0x080203C7);
    mem.writeU8(types.addr.reachability_visible_flag, 1);
    rt.r[0] = types.addr.cursor_anim_proc_script;
    rt.r[1] = 0xFF;
    _ = callAbiPreservingLr(low_peel_6.func_0801320C, 0x080203D5);
    mem.writeU16(rt.r[0] +% types.ProcSlot.timer_1e_off, mode);
}

/// Show BG2 reachability overlay with mode `u16(r2)` (`0x08020380`).
pub fn showReachabilityOverlay() callconv(.c) void {
    if (!abi.enter(0x08020380)) return;
    if (comptime hal.config.is_native) {
        showReachabilityOverlayNative(rt.r[0], rt.r[1], @truncate(rt.r[2]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(7);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            if (!abi.call(low_peel_3.func_08011910, 0x0802038B)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x0);
            continue :blk 2;
        },2 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.cpuAdd(&rt.r[6], rt.r[5], 0x1, true);
            continue :blk 3;
        },3 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080203DC);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[2] = abi.read16(rt.r[1] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 20));
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            if (!abi.call(updateReachabilityHighlightTile, 0x080203B1)) return;
            continue :blk 4;
        },4 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0xF, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 3;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[5], 0xA, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 6;
        },6 => {
            abi.fetches(4);
            if (!hw.markDisplayDirtyCall(0x080203C7)) return;
            continue :blk 7;
        },7 => {
            abi.fetches(9);
            rt.r[1] = abi.read32(0x080203E0);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x080203E4);
            abi.setRegNz(&rt.r[1], 0xFF);
            if (!proc.spawnProcCall(0x080203D5)) return;
            continue :blk 8;
        },8 => {
            abi.fetches(6);
            abi.write16(rt.r[0] +% 0x1E, @truncate(rt.r[7]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Draw the 4 animated corner brackets around rectangle `(x, y, w, h)` using `hw.func_0801B888` (`0x08020584`).
pub fn drawCursorCornerBracketsNative(x: u8, y: u8, w: u8, h: u8) void {
    const t = mem.readU32(types.addr.frame_gate_mask) % 0x21;
    const off: u32 = if (t <= 4) 2 else if (t <= 8) 1 else if (t <= 0x1C) 0 else 1;
    const x1: u32 = @as(u32, x) +% off;
    const y1: u32 = (@as(u32, y) +% off) | 0x400;
    const x2: u32 = @as(u32, x) +% w -% off;
    const y2: u32 = (@as(u32, y) +% h -% off) | 0x400;

    rt.r[0] = x1;
    rt.r[1] = y1;
    rt.r[2] = types.addr.cursor_corner_oam_tl;
    rt.r[3] = 0x1368;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x080205EF);

    rt.r[0] = x2;
    rt.r[1] = y1;
    rt.r[2] = types.addr.cursor_corner_oam_tr;
    rt.r[3] = 0x1368;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x08020601);

    rt.r[0] = x1;
    rt.r[1] = y2;
    rt.r[2] = types.addr.cursor_corner_oam_bl;
    rt.r[3] = 0x1368;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x08020617);

    rt.r[0] = x2;
    rt.r[1] = y2;
    rt.r[2] = types.addr.cursor_corner_oam_br;
    rt.r[3] = 0x1368;
    _ = callAbiPreservingLr(hw.func_0801B888, 0x08020623);
}

/// Draw 4 animated cursor corner bracket sprites `(u8 r0, u8 r1, u8 r2, u8 r3)` (`0x08020584`).
pub fn drawCursorCornerBrackets() callconv(.c) void {
    if (!abi.enter(0x08020584)) return;
    if (comptime hal.config.is_native) {
        drawCursorCornerBracketsNative(
            @truncate(rt.r[0]),
            @truncate(rt.r[1]),
            @truncate(rt.r[2]),
            @truncate(rt.r[3]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(24);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x8;
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 24);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 24);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[3], rt.r[3] << 24);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 24);
            abi.write32(rt.r[13] +% 0x4, rt.r[3]);
            rt.r[0] = abi.read32(0x080205BC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x080205B1)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[7], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x2);
            continue :blk 6;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[7], 0x1C, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[7], 0x1);
            continue :blk 6;
        },6 => {
            abi.fetches(18);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[7], true);
            rt.r[9] = rt.r[0];
            rt.r[0] = rt.r[10];
            rt.cpuAdd(&rt.r[4], rt.r[0], rt.r[7], true);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            rt.r[8] = rt.r[0];
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.r[2] = abi.read32(0x08020634);
            rt.r[6] = abi.read32(0x08020638);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x080205EF)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[7], 0x0);
            continue :blk 6;
        },8 => {
            abi.fetches(11);
            rt.r[0] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[5], rt.r[5], rt.r[0], true);
            rt.cpuSub(&rt.r[5], rt.r[5], rt.r[7], true);
            rt.r[2] = abi.read32(0x0802063C);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08020601)) return;
            continue :blk 9;
        },9 => {
            abi.fetches(13);
            rt.r[4] = abi.read32(rt.r[13] +% 0x4);
            rt.r[4] +%= rt.r[10];
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[7], true);
            rt.r[0] = rt.r[8];
            abi.setRegNz(&rt.r[4], rt.r[4] | rt.r[0]);
            rt.r[2] = abi.read32(0x08020640);
            rt.r[0] = rt.r[9];
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08020617)) return;
            continue :blk 10;
        },10 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(0x08020644);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[3], rt.r[6], 0x0, true);
            if (!hw.drawDispatchCall(0x08020623)) return;
            continue :blk 11;
        },11 => {
            abi.fetches(10);
            rt.r[13] +%= 0x8;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Draw the animated tactical map cursor sprite for `mode` (`4`/`5`/`6`) at screen `(x, y)` (`0x0802064C`).
pub fn drawMapCursorSpriteNative(x: i16, y: i16, mode: i16) void {
    const t = mem.readU32(types.addr.frame_gate_mask) % 0x21;
    const anim: u8 = if (t <= 4) 0 else if (t <= 8) 2 else if (t <= 0x1C) 4 else 2;
    const base = types.addr.cursor_sprite_oam_base;

    var idx: u8 = anim;
    var sprite_ptr: u32 = 0;
    var ret_addr: u32 = 0x080207A9;
    switch (mode) {
        4 => {
            if (x <= 0xCF) {
                if (y <= 0x8F) {
                    idx = anim +% 6;
                    sprite_ptr = base +% 0x14;
                } else {
                    sprite_ptr = base +% 0x28;
                }
            } else {
                if (y <= 0x7F) {
                    idx = anim +% 0x12;
                    sprite_ptr = base +% 0x3C;
                } else {
                    idx = anim +% 0xC;
                    sprite_ptr = base +% 0x00;
                }
            }
        },
        5 => {
            if (x <= 0xCF) {
                if (y <= 0x8F) {
                    idx = anim +% 6;
                    sprite_ptr = base +% 0x64;
                } else {
                    sprite_ptr = base +% 0x78;
                }
            } else {
                if (y <= 0x7F) {
                    idx = anim +% 0x12;
                    sprite_ptr = base +% 0x8C;
                } else {
                    idx = anim +% 0xC;
                    sprite_ptr = base +% 0x50;
                }
            }
        },
        6 => {
            ret_addr = 0x08020855;
            if (x <= 0xCF) {
                if (y <= 0x8F) {
                    idx = anim +% 6;
                    sprite_ptr = base +% 0xB4;
                } else {
                    sprite_ptr = base +% 0xC8;
                }
            } else {
                if (y <= 0x7F) {
                    idx = anim +% 0x12;
                    sprite_ptr = base +% 0xDC;
                } else {
                    idx = anim +% 0xC;
                    sprite_ptr = base +% 0xA0;
                }
            }
        },
        else => return,
    }

    const dx: i32 = mem.readI16(types.addr.cursor_oam_offset_table +% (@as(u32, idx) << 1));
    const dy: i32 = mem.readI16(types.addr.cursor_oam_offset_table +% ((@as(u32, idx) +% 1) << 1));
    rt.r[13] -%= 8;
    mem.writeU32(rt.r[13] +% 0, 0x0000_1368);
    mem.writeU32(rt.r[13] +% 4, 0);
    rt.r[0] = @bitCast(@as(i32, x) +% dx);
    rt.r[1] = @bitCast(@as(i32, y) +% dy);
    rt.r[2] = sprite_ptr;
    rt.r[3] = 0;
    _ = callAbiPreservingLr(low_peel_1.func_080157E4, ret_addr);
    rt.r[13] +%= 8;
}

/// Draw the map cursor sprite for `(i16 r0, i16 r1, i16 r2)` (`0x0802064C`).
pub fn drawMapCursorSprite() callconv(.c) void {
    if (!abi.enter(0x0802064C)) return;
    if (comptime hal.config.is_native) {
        drawMapCursorSpriteNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(19);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[0] = abi.read32(0x0802067C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x0802066F)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x8, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x0);
            continue :blk 6;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[4], 0x1C, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 5;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[4], 0x2);
            continue :blk 6;
        },6 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if (rt.CPU_Z) {
                continue :blk 9;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], 0x4);
            continue :blk 6;
        },8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 10;
        },9 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            continue :blk 12;
        },10 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },12 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 17;
        },13 => {
            abi.fetches(3);
            continue :blk 18;
        },14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 19;
        },15 => {
            abi.fetches(3);
            continue :blk 21;
        },16 => {
            abi.fetches(3);
            continue :blk 18;
        },17 => {
            abi.fetches(3);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            continue :blk 22;
        },18 => {
            abi.fetches(6);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x8F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },20 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 26;
            }
            continue :blk 25;
        },21 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0xCF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 28;
            }
            continue :blk 27;
        },22 => {
            abi.fetches(3);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 30;
            }
            continue :blk 29;
        },23 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080206C8);
            continue :blk 31;
        },24 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x080206D0);
            continue :blk 31;
        },25 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080206EC);
            continue :blk 31;
        },26 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x08020704);
            continue :blk 31;
        },27 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x8F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 33;
            }
            continue :blk 32;
        },28 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 35;
            }
            continue :blk 34;
        },29 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x8F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 37;
            }
            continue :blk 36;
        },30 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x7F, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 39;
            }
            continue :blk 38;
        },31 => {
            abi.fetches(5);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x08020708);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            continue :blk 40;
        },32 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080207D8);
            continue :blk 41;
        },33 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x080207E0);
            continue :blk 41;
        },34 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080207FC);
            continue :blk 41;
        },35 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0802085C);
            continue :blk 41;
        },36 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x6, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x0802072C);
            continue :blk 42;
        },37 => {
            abi.fetches(4);
            rt.r[6] = abi.read32(0x08020734);
            continue :blk 42;
        },38 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x08020750);
            continue :blk 42;
        },39 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 24);
            rt.r[6] = abi.read32(0x080207AC);
            continue :blk 42;
        },40 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            continue :blk 43;
        },41 => {
            abi.fetches(39);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x08020860);
            rt.r[7] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            abi.setRegNz(&rt.r[7], 0xDA);
            abi.setRegNz(&rt.r[7], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[3] = abi.read32(0x08020864);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_080157E4, 0x08020855)) return;
            continue :blk 18;
        },42 => {
            abi.fetches(6);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x080207B0);
            rt.r[7] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[7]);
            continue :blk 43;
        },43 => {
            abi.fetches(35);
            abi.setRegNz(&rt.r[7], 0xDA);
            abi.setRegNz(&rt.r[7], rt.r[7] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            rt.r[3] = abi.read32(0x080207B4);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[3], true);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[5], 16));
            rt.cpuAdd(&rt.r[2], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            rt.cpuAdd(&rt.r[2], rt.r[6], 0x0, true);
            if (!abi.call(low_peel_1.func_080157E4, 0x080207A9)) return;
            continue :blk 44;
        },44 => {
            abi.fetches(3);
            continue :blk 18;
        },
        else => unreachable,
    }
}

/// Draw contextual tactical cursor icon (normal/capture/load/supply/join/etc.) and map cursor sprite at `(x, y)` (`0x08020868`).
pub fn drawContextMapCursorNative(x: i16, y: i16, cursor_kind: i16) void {
    var kind: i16 = cursor_kind;
    var icon_idx: i16 = 0;

    const anim33 = struct {
        inline fn f(v: u32) i16 {
            return if (v <= 4) 0 else if (v <= 8) 1 else if (v <= 0x1C) 1 else 2;
        }
    };
    const anim_8_11 = struct {
        inline fn f(v: u32, k: i16) i16 {
            const base: i16 = if (v <= 3) 3 else if (v <= 5) 4 else if (v <= 0x15) 5 else 4;
            return base +% (k -% 8) *% 3;
        }
    };
    const anim_12_13 = struct {
        inline fn f(v: u32, k: i16) i16 {
            const base: i16 = if (v <= 3) 15 else if (v <= 5) 16 else if (v <= 0x15) 17 else 16;
            return base +% (k -% 12) *% 3;
        }
    };

    switch (cursor_kind) {
        0 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x21;
            const ws = mem.cameraStateAddr();
            const tx: i16 = @truncate((@as(i32, x) +% mem.readI16(ws +% types.CameraState.cam_px_x_off)) >> 4);
            const ty: i16 = @truncate((@as(i32, y) +% mem.readI16(ws +% types.CameraState.cam_px_y_off)) >> 4);
            const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(ty)));
            const u_val = mem.readU8(ws +% types.MapWorkspace.unit_layer_off +% @as(u32, @bitCast(@as(i32, row_off) +% tx)));
            if (u_val == 0 and isOwnedProductionFacilityAtTileNative(tx, ty) != 0) {
                kind = 4;
                icon_idx = if (f <= 4) 10 else if (f <= 8) 11 else if (f <= 0x1C) 12 else 11;
            } else {
                icon_idx = anim33.f(f);
            }
        },
        1 => {
            icon_idx = anim33.f(mem.readU32(types.addr.frame_gate_mask) % 0x21);
        },
        2 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x14;
            icon_idx = if (f <= 4) 6 else if (f <= 9) 7 else if (f <= 0xE) 8 else 9;
        },
        3 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x1C;
            icon_idx = if (f <= 5) 3 else if (f <= 8) 4 else if (f <= 0x19) 5 else 4;
        },
        4 => {},
        5, 6 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x21;
            icon_idx = if (f <= 4) 10 else if (f <= 8) 11 else if (f <= 0x1C) 12 else 11;
        },
        7 => {
            const f = mem.readU32(types.addr.frame_gate_mask) % 0x1A;
            icon_idx = if (f <= 0xF) 0 else if (f <= 0x12) 1 else if (f <= 0x16) 2 else 1;
        },
        8, 9, 10, 11 => {
            icon_idx = anim_8_11.f(mem.readU32(types.addr.frame_gate_mask) % 0x18, cursor_kind);
        },
        12, 13 => {
            icon_idx = anim_12_13.f(mem.readU32(types.addr.frame_gate_mask) % 0x18, cursor_kind);
        },
        else => {},
    }

    if (kind < 6) {
        const preview = types.addr.cursor_action_preview;
        mem.writeU16(preview +% 0, @bitCast(x));
        mem.writeU16(preview +% 2, @bitCast(y));
        mem.writeU16(preview +% 4, @bitCast(icon_idx));
        rt.r[0] = @bitCast(@as(i32, mem.readI16(preview +% 0)));
        rt.r[1] = @bitCast(@as(i32, @as(i16, @truncate(@as(i32, y) | 0x400))));
        rt.r[2] = mem.readU32(types.addr.cursor_action_icon_oam_a +% (@as(u32, @bitCast(@as(i32, mem.readI16(preview +% 4)))) << 2));
        rt.r[3] = 0x308;
        _ = callAbiPreservingLr(hw.func_0801B888, 0x08020ACF);
    } else {
        rt.r[13] -%= 8;
        mem.writeU32(rt.r[13] +% 0, 0x0000_1368);
        mem.writeU32(rt.r[13] +% 4, 0);
        rt.r[0] = @bitCast(@as(i32, x));
        rt.r[1] = @bitCast(@as(i32, y));
        rt.r[2] = mem.readU32(types.addr.cursor_action_icon_oam_b +% (@as(u32, @bitCast(@as(i32, icon_idx))) << 2));
        rt.r[3] = 0;
        _ = callAbiPreservingLr(low_peel_1.func_080157E4, 0x08020B27);
        rt.r[13] +%= 8;
    }

    drawMapCursorSpriteNative(x, y, kind);
}

/// Draw context-sensitive map cursor icon and sprite `(i16 r0, i16 r1, i16 r2)` (`0x08020868`).
pub fn drawContextMapCursor() callconv(.c) void {
    if (!abi.enter(0x08020868)) return;
    if (comptime hal.config.is_native) {
        drawContextMapCursorNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    @setEvalBranchQuota(100_000);
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(35);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[13] -%= 0x10;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[8] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.setRegNz(&rt.r[1], 0x0);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            abi.write32(rt.r[13] +% 0xC, rt.r[1]);
            rt.r[3] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x080208B8);
            rt.r[1] = abi.read16(rt.r[3] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[4], 0xDA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[3] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[3] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[3] +% 0x5, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[7], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuSub(null, rt.r[0], 0xD, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(0x080208BC);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            switch (rt.r[0] & ~@as(u32, 1)) {
                0x080208F8 => continue :blk 3,
                0x08020964 => continue :blk 4,
                0x08020990 => continue :blk 5,
                0x080209B8 => continue :blk 6,
                0x08020A94 => continue :blk 11,
                0x080209E0 => continue :blk 7,
                0x08020A08 => continue :blk 8,
                0x08020A30 => continue :blk 9,
                0x08020A60 => continue :blk 10,
                else => {},
            }
            dispatch.awre_cpu_bx(rt.r[0] | 1);
            return;
        },2 => {
            abi.fetches(3);
            continue :blk 11;
        },3 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08020954);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x08020903)) return;
            continue :blk 12;
        },4 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802098C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x0802096F)) return;
            continue :blk 13;
        },5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080209B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!math.modUnsigned32Call(0x0802099B)) return;
            continue :blk 14;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080209DC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1C);
            if (!math.modUnsigned32Call(0x080209C3)) return;
            continue :blk 15;
        },7 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020A04);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x21);
            if (!math.modUnsigned32Call(0x080209EB)) return;
            continue :blk 16;
        },8 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020A2C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1A);
            if (!math.modUnsigned32Call(0x08020A13)) return;
            continue :blk 17;
        },9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020A5C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!math.modUnsigned32Call(0x08020A3B)) return;
            continue :blk 18;
        },10 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08020AD8);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x18);
            if (!math.modUnsigned32Call(0x08020A6B)) return;
            continue :blk 19;
        },11 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[7], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x6, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },12 => {
            abi.fetches(3);
            continue :blk 22;
        },13 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 23;
        },14 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x6);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 24;
        },15 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 25;
        },16 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 26;
        },17 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 27;
        },18 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },19 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0xF);
            rt.cpuSub(null, rt.r[0], 0x3, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 30;
        },20 => {
            abi.fetches(26);
            rt.r[2] = abi.read32(0x08020ADC);
            rt.r[4] = rt.r[8];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[2] +% 0x2, @truncate(rt.r[6]));
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[5]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            abi.setRegNz(&rt.r[4], 0x80);
            abi.setRegNz(&rt.r[4], rt.r[4] << 3);
            rt.cpuAdd(&rt.r[3], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[6], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            rt.r[3] = abi.read32(0x08020AE0);
            abi.setRegNz(&rt.r[4], 0x4);
            rt.r[2] = rt.sext16(abi.read16(rt.r[2] +% rt.r[4]));
            abi.setRegNz(&rt.r[2], rt.r[2] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[3], 0xC2);
            abi.setRegNz(&rt.r[3], rt.r[3] << 2);
            if (!hw.drawDispatchCall(0x08020ACF)) return;
            continue :blk 32;
        },21 => {
            abi.fetches(35);
            rt.r[2] = rt.r[13] +% 0x8;
            rt.r[0] = abi.read32(0x08020B40);
            rt.r[3] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[4], 0xDA);
            abi.setRegNz(&rt.r[4], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read8(rt.r[2] +% 0x5);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x5, @truncate(rt.r[0]));
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.r[8] = rt.r[3];
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[3], 16));
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            rt.r[3] = abi.read32(0x08020B44);
            abi.setRegNz(&rt.r[2], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[3], true);
            rt.r[2] = abi.read32(rt.r[2] +% 0x0);
            rt.r[3] = abi.read32(rt.r[13] +% 0x8);
            rt.r[4] = abi.read32(rt.r[13] +% 0xC);
            abi.setRegNz(&rt.r[5], 0x0);
            abi.write32(rt.r[13] +% 0x4, rt.r[5]);
            abi.write32(rt.r[13] +% 0x0, rt.r[4]);
            if (!abi.call(low_peel_1.func_080157E4, 0x08020B27)) return;
            continue :blk 33;
        },22 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            rt.r[0] = abi.read32(0x08020958);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            continue :blk 34;
        },23 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 36;
            }
            continue :blk 35;
        },24 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x7);
            rt.cpuSub(null, rt.r[0], 0x9, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 37;
        },25 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 38;
        },26 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[5], 0xA);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 39;
        },27 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[0], 0x12, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 40;
        },28 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x4);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 41;
        },29 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], 0x8, true);
            continue :blk 42;
        },30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x10);
            rt.cpuSub(null, rt.r[0], 0x5, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 43;
        },31 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], 0xC, true);
            continue :blk 42;
        },32 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[6], rt.r[6] << 16);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            continue :blk 44;
        },33 => {
            abi.fetches(3);
            rt.r[0] = rt.r[8];
            continue :blk 44;
        },34 => {
            abi.fetches(25);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[0], 4));
            abi.setRegNz(&rt.r[0], rt.r[4] << 1);
            rt.r[1] = abi.read32(0x0802095C);
            rt.cpuAdd(&rt.r[3], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[12] = rt.r[3];
            rt.r[3] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[3], 0x4);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[3]));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 4));
            rt.r[0] = rt.r[12];
            rt.r[3] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.r[12] = rt.r[3];
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.r[2] +%= rt.r[12];
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 45;
        },35 => {
            abi.fetches(3);
            continue :blk 11;
        },36 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 48;
            }
            continue :blk 47;
        },37 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x9);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 49;
        },38 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x19, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 50;
        },39 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0xB);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 51;
        },40 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x16, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 52;
        },41 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[5], 0x3);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 53;
        },42 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[1], rt.r[0] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            continue :blk 11;
        },43 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x15, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 31;
            }
            continue :blk 54;
        },44 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[6], 16));
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[7], 16));
            if (!abi.call(drawMapCursorSprite, 0x08020B33)) return;
            continue :blk 55;
        },45 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(isOwnedProductionFacilityAtTile, 0x08020949)) return;
            continue :blk 56;
        },46 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            continue :blk 23;
        },47 => {
            abi.fetches(3);
            continue :blk 11;
        },48 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1C, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 58;
            }
            continue :blk 57;
        },49 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x8);
            continue :blk 11;
        },50 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x5);
            continue :blk 11;
        },51 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1C, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 11;
            }
            continue :blk 59;
        },52 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x2);
            continue :blk 11;
        },53 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x5);
            continue :blk 29;
        },54 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[5], 0x11);
            continue :blk 31;
        },55 => {
            abi.fetches(8);
            rt.r[13] +%= 0x10;
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },56 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 46;
            }
            continue :blk 60;
        },57 => {
            abi.fetches(3);
            continue :blk 11;
        },58 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0x2);
            continue :blk 11;
        },59 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[5], 0xC);
            continue :blk 11;
        },60 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[7], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            continue :blk 26;
        },
        else => unreachable,
    }
}

/// Draw context map cursor at `(x, y)` if menu state `0x13` is inactive (`0x08020B48`).
pub fn drawMapCursorIfMenuInactiveNative(x: i16, y: i16, cursor_kind: i16) void {
    rt.r[0] = 0x13;
    _ = callAbiPreservingLr(menu.func_08018B68, 0x08020B5D);
    if (@as(u8, @truncate(rt.r[0])) == 1) return;
    drawContextMapCursorNative(x, y, cursor_kind);
}

/// Draw context map cursor `(i16 r0, i16 r1, i16 r2)` if menu is inactive (`0x08020B48`).
pub fn drawMapCursorIfMenuInactive() callconv(.c) void {
    if (!abi.enter(0x08020B48)) return;
    if (comptime hal.config.is_native) {
        drawMapCursorIfMenuInactiveNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            @bitCast(@as(u16, @truncate(rt.r[2]))),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[6], rt.r[2] >> 16);
            abi.setRegNz(&rt.r[0], 0x13);
            if (!abi.call(menu.func_08018B68, 0x08020B5D)) return;
            continue :blk 1;
        },
        1 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[2], rt.r[6] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            if (!abi.call(drawContextMapCursor, 0x08020B75)) return;
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Smoothly halve pixel cursor distance towards `(target_x, target_y)`, snapping within 1px, and write outputs (`0x08020B7C`).
pub fn easeCursorPxTowardsNative(target_x: i16, target_y: i16, unused_r2: u32, out_x_ptr: u32, out_y_ptr: u32) void {
    _ = unused_r2;
    const tx: u16 = @bitCast(target_x);
    const ty: u16 = @bitCast(target_y);
    var cur_x: u16 = mem.readU16(types.addr.cursor_x_px);
    var cur_y: u16 = mem.readU16(types.addr.cursor_y_px);

    const dx: i32 = @as(i32, target_x) - @as(i32, cur_x);
    const abs_x: i32 = if (dx < 0) -dx else dx;
    if (abs_x > 0) {
        if (abs_x == 1) {
            cur_x = tx;
        } else {
            cur_x = @truncate(@as(u32, @bitCast(@as(i32, cur_x) + (dx >> 1))));
        }
    }

    const dy: i32 = @as(i32, target_y) - @as(i32, cur_y);
    const abs_y: i32 = if (dy < 0) -dy else dy;
    if (abs_y > 0) {
        if (abs_y == 1) {
            cur_y = ty;
        } else {
            cur_y = @truncate(@as(u32, @bitCast(@as(i32, cur_y) + (dy >> 1))));
        }
    }

    mem.writeCursorPx(cur_x, cur_y);
    mem.writeU16(out_x_ptr, cur_x);
    mem.writeU16(out_y_ptr, cur_y);
}

/// Ease pixel cursor towards `(i16 r0, i16 r1)` writing `*u16(r3)` and `*(u16*)[sp+0]` (`0x08020B7C`).
pub fn easeCursorPxTowards() callconv(.c) void {
    if (!abi.enter(0x08020B7C)) return;
    if (comptime hal.config.is_native) {
        easeCursorPxTowardsNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
            rt.r[3],
            mem.readU32(rt.r[13]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(16);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.cpuAdd(&rt.r[7], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[6], rt.r[1] >> 16);
            rt.r[1] = abi.read32(0x08020BA0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.r[4] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.r[12] = rt.r[1];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },4 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },5 => {
            abi.fetches(3);
            continue :blk 4;
        },6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 11;
        },7 => {
            abi.fetches(3);
            continue :blk 11;
        },8 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[0] >> 16);
            continue :blk 4;
        },9 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },10 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },11 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[3], rt.r[5], 0x0, true);
            continue :blk 4;
        },12 => {
            abi.fetches(3);
            continue :blk 15;
        },13 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 16;
        },14 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 17;
            }
            continue :blk 18;
        },15 => {
            abi.fetches(11);
            rt.r[0] = rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[4]));
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x14);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },16 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[4], rt.r[5] >> 16);
            continue :blk 15;
        },17 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 1));
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            continue :blk 15;
        },18 => {
            abi.fetches(3);
            continue :blk 16;
        },
        else => unreachable,
    }
}

/// Step pixel cursor by +/-4px towards `(target_x, target_y)` (snapping both axes if either delta > 16) and write outputs (`0x08020C0C`).
pub fn stepCursorPxTowardsNative(target_x: i16, target_y: i16, unused_r2: u32, out_x_ptr: u32, out_y_ptr: u32) void {
    _ = unused_r2;
    const tx: u16 = @bitCast(target_x);
    const ty: u16 = @bitCast(target_y);
    var cur_x: u16 = mem.readU16(types.addr.cursor_x_px);
    var cur_y: u16 = mem.readU16(types.addr.cursor_y_px);

    const dx: i32 = @as(i32, target_x) - @as(i32, cur_x);
    const abs_x: i32 = if (dx < 0) -dx else dx;
    const dy: i32 = @as(i32, target_y) - @as(i32, cur_y);
    const abs_y: i32 = if (dy < 0) -dy else dy;

    if (abs_x > 0x10 or abs_y > 0x10) {
        cur_x = tx;
        cur_y = ty;
    } else {
        if (abs_x > 0) {
            if (dx > 0) {
                cur_x +%= 4;
            } else if (dx < 0) {
                cur_x -%= 4;
            }
        }
        if (abs_y > 0) {
            if (dy > 0) {
                cur_y +%= 4;
            } else if (dy < 0) {
                cur_y -%= 4;
            }
        }
    }

    mem.writeCursorPx(cur_x, cur_y);
    mem.writeU16(out_x_ptr, cur_x);
    mem.writeU16(out_y_ptr, cur_y);
}

/// Step pixel cursor towards `(i16 r0, i16 r1)` writing `*u16(r3)` and `*(u16*)[sp+0]` (`0x08020C0C`).
pub fn stepCursorPxTowards() callconv(.c) void {
    if (!abi.enter(0x08020C0C)) return;
    if (comptime hal.config.is_native) {
        stepCursorPxTowardsNative(
            @bitCast(@as(u16, @truncate(rt.r[0]))),
            @bitCast(@as(u16, @truncate(rt.r[1]))),
            rt.r[2],
            rt.r[3],
            mem.readU32(rt.r[13]),
        );
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(18);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[8];
            pushRegs(&.{ 7 });
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[5], rt.r[1] >> 16);
            rt.r[1] = abi.read32(0x08020C34);
            rt.r[4] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            abi.setRegNz(&rt.r[7], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[0], rt.r[4], true);
            rt.r[8] = rt.r[1];
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(6);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.setRegNz(&rt.r[6], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[6], rt.r[5] << 16);
            rt.cpuSub(null, rt.r[2], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },3 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.cpuAdd(&rt.r[6], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },4 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[4], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[3], rt.r[6] >> 16);
            continue :blk 8;
        },5 => {
            abi.fetches(3);
            continue :blk 3;
        },6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x10, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 9;
        },7 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x10, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 4;
        },8 => {
            abi.fetches(14);
            rt.r[0] = rt.r[8];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[3]));
            rt.r[0] = rt.r[12];
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[4]));
            rt.r[0] = abi.read32(rt.r[13] +% 0x18);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[3]));
            popRegsSeq(&.{ 3 });
            rt.r[8] = rt.r[3];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },9 => {
            abi.fetches(3);
            continue :blk 10;
        },10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[7] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(&rt.r[2], rt.r[1], rt.r[4], true);
            rt.cpuAdd(&rt.r[5], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },11 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },12 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[1], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 14;
        },13 => {
            abi.fetches(3);
            continue :blk 15;
        },14 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[5], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },15 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[6], 16));
            rt.cpuSub(&rt.r[0], rt.r[2], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 19;
            }
            continue :blk 18;
        },16 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 21;
            }
            continue :blk 20;
        },17 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x4, true);
            continue :blk 22;
        },18 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },19 => {
            abi.fetches(5);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[2], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 24;
        },20 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[4], 0x4, true);
            continue :blk 22;
        },21 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            continue :blk 25;
        },22 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 25;
        },23 => {
            abi.fetches(3);
            continue :blk 8;
        },24 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[6], 16));
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 27;
            }
            continue :blk 26;
        },25 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[4], rt.r[0], 0x0, true);
            continue :blk 15;
        },26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 29;
            }
            continue :blk 28;
        },27 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x4, true);
            continue :blk 30;
        },28 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[3], 0x4, true);
            continue :blk 30;
        },29 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            continue :blk 31;
        },30 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            continue :blk 31;
        },31 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[3], rt.r[0], 0x0, true);
            continue :blk 8;
        },
        else => unreachable,
    }
}

/// Step cursor tile & `cursor_snap_tile_pos` from AI held D-pad input when camera is idle (`0x08021010`).
pub fn stepAiDpadCursorRepeatNative() void {
    const ws = mem.cameraStateAddr();
    if ((mem.readU16(ws +% types.CameraState.flags_10_off) & 0xF) != 0) return;

    const dir_idx = (mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4)) >> 4) & 0xF;
    const dx = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2));
    const dy = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2) +% 2);

    if (dx < 0) {
        const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(ox +% 2))));
    } else if (dx > 0) {
        const ox = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(ox +% 0xC))));
    }

    if (dy < 0) {
        const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(oy +% 2))));
    } else if (dy > 0) {
        const oy = types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(oy +% 0x7))));
    }

    const next_tx: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_x)) +% dx;
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    if (next_tx >= 0 and next_tx < width) {
        const cur_sx = mem.readU16(types.addr.cursor_snap_tile_pos);
        mem.writeU16(types.addr.cursor_snap_tile_pos, cur_sx +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dx) << 2)))));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(next_tx))));
    }

    const next_ty: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_y)) +% dy;
    const height: i32 = mem.readU16(ws +% types.CameraState.height_off);
    if (next_ty >= 0 and next_ty < height) {
        const cur_sy = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
        mem.writeU16(types.addr.cursor_snap_tile_pos +% 2, cur_sy +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dy) << 2)))));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(next_ty))));
    }
}

/// Step cursor from AI held D-pad repeat state (`0x08021010`).
pub fn stepAiDpadCursorRepeat() callconv(.c) void {
    if (!abi.enter(0x08021010)) return;
    if (comptime hal.config.is_native) {
        stepAiDpadCursorRepeatNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[1] = abi.read32(0x080210DC);
            rt.r[6] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[2] = abi.read16(rt.r[6] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(17);
            rt.r[0] = abi.read32(0x080210E0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 4);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[0] = abi.read32(0x080210E4);
            abi.setRegNz(&rt.r[3], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.r[12] = rt.r[0];
            rt.r[5] = abi.read32(0x080210E8);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(7);
            rt.r[6] = abi.read16(rt.r[6] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },4 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xC, true);
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(9);
            rt.r[0] = rt.r[12];
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            continue :blk 8;
        },8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[3], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(8);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x7, true);
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[0]));
            continue :blk 10;
        },10 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[2] +% rt.r[0]));
            rt.r[1] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[3], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },11 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 13;
        },12 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.r[1] = rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[3] = rt.sext16(abi.read16(rt.r[0] +% rt.r[1]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[3], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 14;
        },13 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080210EC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x0, @truncate(rt.r[2]));
            continue :blk 12;
        },14 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            continue :blk 15;
        },15 => {
            abi.fetches(3);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 16;
        },16 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080210EC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 2);
            rt.r[3] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[2]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Step cursor tile & `cursor_snap_tile_pos` from newly-pressed D-pad input when camera is idle and play cursor SFX (`0x080210F0`).
pub fn stepPlayerDpadCursorNative() void {
    const ws = mem.cameraStateAddr();
    if ((mem.readU16(ws +% types.CameraState.flags_10_off) & 0xF) != 0) return;

    const dir_idx = (mem.readU16(mem.readU32(types.addr.ai_input_state_ptr_31b4) +% 2) >> 4) & 0xF;
    const dx = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2));
    const dy = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2) +% 2);

    const next_tx: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_x)) +% dx;
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    if (next_tx >= 0 and next_tx < width) {
        const cur_sx = mem.readU16(types.addr.cursor_snap_tile_pos);
        mem.writeU16(types.addr.cursor_snap_tile_pos, cur_sx +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dx) << 2)))));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(next_tx))));
        if (dx != 0) {
            rt.r[0] = 0x6A;
            _ = callAbiPreservingLr(sound.func_0803D880, 0x08021141);
        }
    }

    const next_ty: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_y)) +% dy;
    const height: i32 = mem.readU16(mem.cameraStateAddr() +% types.CameraState.height_off);
    if (next_ty >= 0 and next_ty < height) {
        const cur_sy = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
        mem.writeU16(types.addr.cursor_snap_tile_pos +% 2, cur_sy +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dy) << 2)))));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(next_ty))));
        if (dy != 0) {
            rt.r[0] = 0x6A;
            _ = callAbiPreservingLr(sound.func_0803D880, 0x0802117B);
        }
    }
}

/// Step cursor from newly-pressed D-pad input (`0x080210F0`).
pub fn stepPlayerDpadCursor() callconv(.c) void {
    if (!abi.enter(0x080210F0)) return;
    if (comptime hal.config.is_native) {
        stepPlayerDpadCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[0] = abi.read32(0x08021180);
            rt.r[5] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[1] = abi.read16(rt.r[5] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x08021184);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 4);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            rt.r[6] = abi.read32(0x08021188);
            rt.r[1] = abi.read32(0x0802118C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[0]));
            rt.r[0] = abi.read16(rt.r[6] +% 0x0);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(5);
            rt.r[5] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[5], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            rt.r[5] = abi.read32(0x08021188);
            rt.r[0] = abi.read32(0x0802118C);
            abi.setRegNz(&rt.r[1], rt.r[4] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[3], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[4], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[3] +% rt.r[4]));
            rt.r[0] = abi.read16(rt.r[5] +% 0x2);
            rt.cpuAdd(&rt.r[2], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[2], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08021190);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[6] +% 0x0, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 7;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08021180);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x08021141)) return;
            continue :blk 4;
        },8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08021190);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[4] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.write16(rt.r[5] +% 0x2, @truncate(rt.r[2]));
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[5]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 9;
        },9 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x0802117B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Step cursor during unit path selection, blocking off-reach moves unless freshly pressed (`0x08021194`).
pub fn stepPathDpadCursorNative() void {
    const ws = mem.cameraStateAddr();
    if ((mem.readU16(ws +% types.CameraState.flags_10_off) & 0xF) != 0) return;

    const input_ptr = mem.readU32(types.addr.ai_input_state_ptr_31b4);
    const newly_pressed = mem.readU16(input_ptr +% 2);
    const dir_idx = (newly_pressed >> 4) & 0xF;
    const dx = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2));
    const dy = mem.readI16(types.addr.dpad_dir_delta_table +% (dir_idx << 2) +% 2);

    const cur_x = mem.readU16(types.addr.cursor_tile_x);
    const cur_y = mem.readU16(types.addr.cursor_tile_y);
    const cand_x = cur_x +% @as(u16, @bitCast(dx));
    const cand_y = cur_y +% @as(u16, @bitCast(dy));

    const cur_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, cur_y));
    const cur_reach: i8 = @bitCast(mem.readU8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, cur_row) +% cur_x)));
    if (cur_reach > 0) {
        const cand_row = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, cand_y));
        const cand_reach = mem.readU8(ws +% types.MapWorkspace.ai_reach_layer_off +% (@as(u32, cand_row) +% cand_x));
        if (cand_reach > 0x78 and newly_pressed != mem.readU16(input_ptr +% 4)) {
            return;
        }
    }

    const next_tx: i32 = @as(i32, cur_x) +% dx;
    const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
    if (next_tx >= 0 and next_tx < width) {
        const cur_sx = mem.readU16(types.addr.cursor_snap_tile_pos);
        mem.writeU16(types.addr.cursor_snap_tile_pos, cur_sx +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dx) << 2)))));
        mem.writeU16(types.addr.cursor_tile_x, @truncate(@as(u32, @bitCast(next_tx))));
        if (dx != 0) {
            rt.r[0] = 0x6A;
            _ = callAbiPreservingLr(sound.func_0803D880, 0x08021257);
        }
    }

    const next_ty: i32 = @as(i32, mem.readU16(types.addr.cursor_tile_y)) +% dy;
    const height: i32 = mem.readU16(mem.cameraStateAddr() +% types.CameraState.height_off);
    if (next_ty >= 0 and next_ty < height) {
        const cur_sy = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
        mem.writeU16(types.addr.cursor_snap_tile_pos +% 2, cur_sy +% @as(u16, @truncate(@as(u32, @bitCast(@as(i32, dy) << 2)))));
        mem.writeU16(types.addr.cursor_tile_y, @truncate(@as(u32, @bitCast(next_ty))));
        if (dy != 0) {
            rt.r[0] = 0x6A;
            _ = callAbiPreservingLr(sound.func_0803D880, 0x0802128F);
        }
    }
}

/// Step path cursor from D-pad input with reachability guard (`0x08021194`).
pub fn stepPathDpadCursor() callconv(.c) void {
    if (!abi.enter(0x08021194)) return;
    if (comptime hal.config.is_native) {
        stepPathDpadCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[1] = abi.read32(0x0802129C);
            rt.r[7] = abi.read32(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], 0xF);
            rt.r[2] = abi.read16(rt.r[7] +% 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[2]);
            rt.r[9] = rt.r[1];
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(43);
            rt.r[0] = abi.read32(0x080212A0);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[12] = rt.r[0];
            rt.r[5] = abi.read16(rt.r[0] +% 0x2);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[1], rt.r[0] >> 16);
            rt.r[8] = rt.r[1];
            abi.setRegNz(&rt.r[6], rt.r[0] >> 20);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[6], rt.r[6] & rt.r[0]);
            rt.r[4] = abi.read32(0x080212A4);
            rt.r[1] = abi.read32(0x080212A8);
            abi.setRegNz(&rt.r[2], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[5] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[3], rt.r[3] << 16);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.r[1] = abi.read16(rt.r[4] +% 0x2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[3], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[3], rt.r[3] | rt.r[0]);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.r[2] = abi.read32(0x080212AC);
            rt.cpuAdd(&rt.r[5], rt.r[7], rt.r[2], true);
            rt.cpuAdd(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.r[4] = abi.read16(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[4], rt.r[0], true);
            rt.r[1] = abi.read32(0x080212B0);
            rt.cpuAdd(&rt.r[2], rt.r[7], rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[1], rt.r[3] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[3] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x78, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            rt.r[7] = abi.read32(0x080212A4);
            rt.r[0] = abi.read32(0x080212A8);
            abi.setRegNz(&rt.r[1], rt.r[6] << 2);
            rt.cpuAdd(&rt.r[4], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[2] = rt.sext16(abi.read16(rt.r[4] +% rt.r[5]));
            rt.r[0] = abi.read16(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[5], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(6);
            rt.r[2] = rt.r[12];
            rt.r[2] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(null, rt.r[8], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },6 => {
            abi.fetches(7);
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(12);
            rt.r[4] = abi.read32(0x080212A4);
            rt.r[0] = abi.read32(0x080212A8);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x2, true);
            rt.cpuAdd(&rt.r[2], rt.r[5], rt.r[0], true);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[1] = rt.sext16(abi.read16(rt.r[2] +% rt.r[5]));
            rt.r[0] = abi.read16(rt.r[4] +% 0x2);
            rt.cpuAdd(&rt.r[3], rt.r[0], rt.r[1], true);
            rt.cpuSub(null, rt.r[3], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 9;
        },8 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080212B4);
            abi.setRegNz(&rt.r[1], rt.r[2] << 2);
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x0, @truncate(rt.r[1]));
            abi.write16(rt.r[7] +% 0x0, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[4] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 10;
        },9 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802129C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[3], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 11;
        },10 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x08021257)) return;
            continue :blk 7;
        },11 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x080212B4);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.r[5] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuAdd(&rt.r[1], rt.r[5], rt.r[1], true);
            abi.write16(rt.r[0] +% 0x2, @truncate(rt.r[1]));
            abi.write16(rt.r[4] +% 0x2, @truncate(rt.r[3]));
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 12;
        },12 => {
            abi.fetches(5);
            if (!sound.playSfxCall(0x6A, 0x0802128F)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Step `addr.camera_step_pos` `(x, y)` by +/-1 towards `addr.cursor_snap_tile_pos` (`0x080212B8`).
pub fn stepCameraTargetTowardsGoalNative() void {
    var cur_x = mem.readU16(types.addr.camera_step_pos);
    const goal_x = mem.readU16(types.addr.cursor_snap_tile_pos);
    if (cur_x < goal_x) {
        cur_x +%= 1;
        mem.writeU16(types.addr.camera_step_pos, cur_x);
    }
    if (cur_x > goal_x) {
        cur_x -%= 1;
        mem.writeU16(types.addr.camera_step_pos, cur_x);
    }

    var cur_y = mem.readU16(types.addr.camera_step_pos +% 2);
    const goal_y = mem.readU16(types.addr.cursor_snap_tile_pos +% 2);
    if (cur_y < goal_y) {
        cur_y +%= 1;
        mem.writeU16(types.addr.camera_step_pos +% 2, cur_y);
    }
    if (cur_y > goal_y) {
        cur_y -%= 1;
        mem.writeU16(types.addr.camera_step_pos +% 2, cur_y);
    }
}

/// Step `camera_step_pos` by +/-1 towards `cursor_snap_tile_pos` (`0x080212B8`).
pub fn stepCameraTargetTowardsGoal() callconv(.c) void {
    if (!abi.enter(0x080212B8)) return;
    if (comptime hal.config.is_native) {
        stepCameraTargetTowardsGoalNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x080212EC);
            rt.r[2] = abi.read32(0x080212F0);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if (rt.CPU_C) {
                continue :blk 2;
            }
            continue :blk 1;
        },1 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[3], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 4;
        },4 => {
            abi.fetches(6);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.r[2] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if (rt.CPU_C) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(5);
            rt.r[0] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[2], true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x2, @truncate(rt.r[0]));
            continue :blk 8;
        },8 => {
            abi.fetches(3);
            rt.recompReturn(rt.r[14]);
            return;
        },
        else => unreachable,
    }
}

/// Sync BG0/BG1/BG2 HOFS/VOFS shadow registers (and `camera_scroll_x/y_off` when `cursor_anim_proc_script` is not active) (`0x080212F4`).
pub fn syncCameraScrollRegistersNative() void {
    rt.r[0] = types.addr.cursor_anim_proc_script;
    _ = callAbiPreservingLr(proc.func_08013B70, 0x080212FD);
    const ws = mem.cameraStateAddr();
    const scroll_x = mem.readU16(ws +% types.CameraState.cam_px_x_off) -% (mem.readU16(ws +% 0xC) << 4);
    const scroll_y = mem.readU16(ws +% types.CameraState.cam_px_y_off) -% (mem.readU16(ws +% 0xE) << 4);
    if (@as(u8, @truncate(rt.r[0])) != 0xFF) {
        mem.writeU16(types.addr.camera_scroll_x_off, scroll_x);
        mem.writeU16(types.addr.camera_scroll_y_off, scroll_y);
    }
    mem.writeU16(types.addr.bg0_hofs_shadow, scroll_x);
    mem.writeU16(types.addr.bg0_vofs_shadow, scroll_y +% 3);
    mem.writeU16(types.addr.bg1_hofs_shadow, scroll_x);
    mem.writeU16(types.addr.bg1_vofs_shadow, scroll_y);
    mem.writeU16(types.addr.bg2_hofs_shadow, scroll_x);
    mem.writeU16(types.addr.bg2_vofs_shadow, scroll_y);
}

/// Sync BG scroll shadow registers from `CameraState` (`0x080212F4`).
pub fn syncCameraScrollRegisters() callconv(.c) void {
    if (!abi.enter(0x080212F4)) return;
    if (comptime hal.config.is_native) {
        syncCameraScrollRegistersNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(6);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x08021370);
            if (!proc.allocProcSlotCall(0x080212FD)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 24));
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(40);
            rt.r[2] = abi.read32(0x08021380);
            rt.r[0] = abi.read32(0x08021378);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[5] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.r[4] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08021384);
            rt.r[3] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.r[3] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x3, true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08021388);
            rt.r[5] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuSub(&rt.r[0], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802138C);
            rt.r[5] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuSub(&rt.r[0], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08021390);
            rt.r[5] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[5] << 4);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[4]));
            rt.r[2] = abi.read32(0x08021394);
            rt.r[1] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[1] << 4);
            rt.cpuSub(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },3 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x08021374);
            rt.r[0] = abi.read32(0x08021378);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = abi.read16(rt.r[1] +% 0xC);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.r[5] = abi.read16(rt.r[1] +% 0x4);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802137C);
            rt.r[3] = abi.read16(rt.r[1] +% 0xE);
            abi.setRegNz(&rt.r[0], rt.r[3] << 4);
            rt.r[1] = abi.read16(rt.r[1] +% 0x6);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 2;
        },
        else => unreachable,
    }
}

/// Update camera scroll state flags (`flags_10 & 0xF`) to follow the tile cursor within the inner viewport and step `cam_px_x/y` by +/-4px (`0x08021398`).
pub fn updateCameraFollowCursorNative() void {
    const ws = mem.cameraStateAddr();
    var flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 3) == 0) {
        const cam_tile_x: u16 = @truncate(@as(u32, @bitCast(types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off))))));
        const rel_x = mem.readU16(types.addr.cursor_tile_x) -% cam_tile_x;
        if (rel_x <= 1) {
            flags |= 2;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
        if (rel_x > 0xC) {
            flags |= 1;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 0xC) == 0) {
        const cam_tile_y: u16 = @truncate(@as(u32, @bitCast(types.MapWorkspace.viewportOriginTile(@bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off))))));
        const rel_y = mem.readU16(types.addr.cursor_tile_y) -% cam_tile_y;
        if (rel_y <= 1) {
            flags |= 4;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
        if (rel_y > 7) {
            flags |= 8;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 1) != 0) {
        var cam_x = mem.readI16(ws +% types.CameraState.cam_px_x_off);
        const width: i32 = mem.readU16(ws +% types.CameraState.width_off);
        if ((width - (@as(i32, cam_x) >> 4)) == 0xF) {
            flags ^= 1;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_x +%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_x_off, @bitCast(cam_x));
            if ((cam_x & 0xF) == 0) {
                flags ^= 1;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 2) != 0) {
        var cam_x = mem.readI16(ws +% types.CameraState.cam_px_x_off);
        if (cam_x == 0) {
            flags ^= 2;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_x -%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_x_off, @bitCast(cam_x));
            if ((cam_x & 0xF) == 0) {
                flags ^= 2;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 4) != 0) {
        var cam_y = mem.readI16(ws +% types.CameraState.cam_px_y_off);
        if (cam_y == 0) {
            flags ^= 4;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_y -%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_y_off, @bitCast(cam_y));
            if ((cam_y & 0xF) == 0) {
                flags ^= 4;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    flags = mem.readU16(ws +% types.CameraState.flags_10_off);
    if ((flags & 8) != 0) {
        var cam_y = mem.readI16(ws +% types.CameraState.cam_px_y_off);
        const height: i32 = mem.readU16(ws +% types.CameraState.height_off);
        if ((height - (@as(i32, cam_y) >> 4)) == 0xA) {
            flags ^= 8;
            mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
        } else {
            cam_y +%= 4;
            mem.writeU16(ws +% types.CameraState.cam_px_y_off, @bitCast(cam_y));
            if ((cam_y & 0xF) == 0) {
                flags ^= 8;
                mem.writeU16(ws +% types.CameraState.flags_10_off, flags);
            }
        }
    }

    syncCameraScrollRegistersNative();
}

/// Update camera position smoothly to follow cursor (`0x08021398`).
pub fn updateCameraFollowCursor() callconv(.c) void {
    if (!abi.enter(0x08021398)) return;
    if (comptime hal.config.is_native) {
        updateCameraFollowCursorNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(11);
            pushRegs(&.{ 4, 5, 6, 14 });
            rt.r[1] = abi.read32(0x080214C4);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[0], 0x3);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuAdd(&rt.r[4], rt.r[1], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[0], 0xC);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080214C8);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 6;
            }
            continue :blk 5;
        },3 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x080214C8);
            rt.r[5] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[1] = abi.read16(rt.r[1] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x1, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 8;
            }
            continue :blk 7;
        },4 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[5], 0x1);
            abi.setRegNz(&rt.r[0], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 9;
        },5 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0xC, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 11;
        },7 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 8;
        },8 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[1], 0x7, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 4;
            }
            continue :blk 12;
        },9 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[6] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuSub(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0xF, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },10 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[5], 0x2);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 15;
        },11 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.r[6] = abi.read16(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
            continue :blk 1;
        },12 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x8);
            rt.r[6] = abi.read16(rt.r[0] +% 0x10);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[6]);
            abi.write16(rt.r[0] +% 0x10, @truncate(rt.r[1]));
            continue :blk 4;
        },13 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            continue :blk 17;
        },14 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[5]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 10;
        },15 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x4);
            abi.setRegNz(&rt.r[6], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },16 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[5], 0x4);
            abi.setRegNz(&rt.r[0], 0x4);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 20;
        },17 => {
            abi.fetches(3);
            if (!rt.CPU_Z) {
                continue :blk 10;
            }
            continue :blk 14;
        },18 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x4, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 16;
            }
            continue :blk 19;
        },19 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[5]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 16;
        },20 => {
            abi.fetches(7);
            rt.r[1] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[2] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },21 => {
            abi.fetches(9);
            rt.r[2] = abi.read32(rt.r[4] +% 0x0);
            rt.r[3] = abi.read16(rt.r[2] +% 0x10);
            abi.setRegNz(&rt.r[4], 0x8);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },22 => {
            abi.fetches(8);
            rt.cpuSub(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 21;
            }
            continue :blk 23;
        },23 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[5]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 21;
        },24 => {
            abi.fetches(9);
            rt.r[1] = abi.read16(rt.r[2] +% 0x6);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 20));
            rt.r[5] = abi.read16(rt.r[2] +% 0x2);
            rt.cpuSub(&rt.r[0], rt.r[5], rt.r[0], true);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },25 => {
            abi.fetches(4);
            if (!abi.call(syncCameraScrollRegisters, 0x080214BF)) return;
            continue :blk 28;
        },26 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x4, true);
            abi.write16(rt.r[2] +% 0x6, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 27;
        },27 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] ^ rt.r[4]);
            abi.write16(rt.r[2] +% 0x10, @truncate(rt.r[0]));
            continue :blk 25;
        },28 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5, 6 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

fn findPropertyCaptureLutIndex(ws: u32, x: u16, y: u16) i16 {
    const lut = types.addr.property_capture_tile_lut;
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
    const cur_tile = mem.readU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell));
    var idx: i16 = 0;
    while (true) {
        const entry = mem.readU16(lut +% (@as(u32, @bitCast(@as(i32, idx))) << 1));
        if (entry == 0xFFFF or entry == cur_tile) break;
        idx +%= 1;
    }
    return idx;
}

/// Update terrain tile at `(x, y)` to the owner `owner_bits` variant from `property_capture_tile_lut`, returning `group * 2` (`0x08021B38`).
pub fn toggleCapturedPropertyTileNative(x: u16, y: u16, owner_bits: u8) i16 {
    const ws = mem.cameraStateAddr();
    const idx = findPropertyCaptureLutIndex(ws, x, y);
    const parity: i32 = @as(i32, idx) & 1;
    const group_x2: i16 = @truncate(@divTrunc(@as(i32, idx), 10) *% 10);
    const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
    const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
    const new_idx: i32 = @as(i32, group_x2) +% @as(i32, owner_bits >> 4) +% parity;
    const new_tile = mem.readU16(types.addr.property_capture_tile_lut +% (@as(u32, @bitCast(new_idx)) << 1));
    mem.writeU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell), new_tile);
    return group_x2;
}

/// Toggle captured property tile at `(u16 r0, u16 r1)` for `u8 r2`, returning `i16` group*2 (`0x08021B38`).
pub fn toggleCapturedPropertyTile() callconv(.c) void {
    if (!abi.enter(0x08021B38)) return;
    if (comptime hal.config.is_native) {
        const res = toggleCapturedPropertyTileNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08021C0C);
            rt.r[1] = abi.read32(0x08021C10);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08021BBB)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(18);
            rt.r[4] = rt.r[8];
            rt.r[6] = abi.read32(0x08021C14);
            rt.r[3] = abi.read32(rt.r[6] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x08021C18);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },3 => {
            abi.fetches(42);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[2], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read32(0x08021C14);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[5] = abi.read32(0x08021C18);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08021C1C);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.setRegNz(&rt.r[2], rt.r[2] << 17);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[3] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x08021C1C);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Update terrain tile at `(x, y)` to the low-group (+10) `owner_bits` variant from `property_capture_tile_lut` iff `group * 2 <= 9`, returning `group * 2` (`0x08021C20`).
pub fn setCapturedPropertyTileIfLowGroupNative(x: u16, y: u16, owner_bits: u8) i16 {
    const ws = mem.cameraStateAddr();
    const idx = findPropertyCaptureLutIndex(ws, x, y);
    const parity: i32 = @as(i32, idx) & 1;
    const group_x2: i16 = @truncate(@divTrunc(@as(i32, idx), 10) *% 10);
    if (group_x2 <= 9) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
        const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
        const new_idx: i32 = @as(i32, group_x2) +% @as(i32, (owner_bits >> 4) +% 10) +% parity;
        const new_tile = mem.readU16(types.addr.property_capture_tile_lut +% (@as(u32, @bitCast(new_idx)) << 1));
        mem.writeU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell), new_tile);
    }
    return group_x2;
}

/// Set low-group captured property tile at `(u16 r0, u16 r1)` for `u8 r2` (`0x08021C20`).
pub fn setCapturedPropertyTileIfLowGroup() callconv(.c) void {
    if (!abi.enter(0x08021C20)) return;
    if (comptime hal.config.is_native) {
        const res = setCapturedPropertyTileIfLowGroupNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08021CF8);
            rt.r[1] = abi.read32(0x08021CFC);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08021CA3)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(18);
            rt.r[4] = rt.r[8];
            rt.r[0] = abi.read32(0x08021D00);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x08021D04);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[3], 0x9, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x08021D08);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(28);
            rt.r[0] = abi.read32(0x08021D00);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[5] = abi.read32(0x08021D04);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08021D08);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xA, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },7 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Update terrain tile at `(x, y)` to the high-group (-0x28) `owner_bits` variant from `property_capture_tile_lut` iff `group * 2 >= 0x28`, returning `group * 2` (`0x08021D0C`).
pub fn setCapturedPropertyTileIfHighGroupNative(x: u16, y: u16, owner_bits: u8) i16 {
    const ws = mem.cameraStateAddr();
    const idx = findPropertyCaptureLutIndex(ws, x, y);
    const parity: i32 = @as(i32, idx) & 1;
    const group_x2: i16 = @truncate(@divTrunc(@as(i32, idx), 10) *% 10);
    if (group_x2 > 0x27) {
        const row_off = mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @intCast(@as(i16, @bitCast(y)))));
        const cell: u32 = @bitCast(@as(i32, row_off) +% @as(i16, @bitCast(x)));
        const new_idx: i32 = @as(i32, group_x2) +% @as(i32, @as(i32, owner_bits >> 4) - 0x28) +% parity;
        const new_tile = mem.readU16(types.addr.property_capture_tile_lut +% (@as(u32, @bitCast(new_idx)) << 1));
        mem.writeU16(types.MapWorkspace.tileAddrU16(ws, types.MapWorkspace.terrain_layer_off, cell), new_tile);
    }
    return group_x2;
}

/// Set high-group captured property tile at `(u16 r0, u16 r1)` for `u8 r2` (`0x08021D0C`).
pub fn setCapturedPropertyTileIfHighGroup() callconv(.c) void {
    if (!abi.enter(0x08021D0C)) return;
    if (comptime hal.config.is_native) {
        const res = setCapturedPropertyTileIfHighGroupNative(@truncate(rt.r[0]), @truncate(rt.r[1]), @truncate(rt.r[2]));
        rt.r[0] = @bitCast(@as(i32, res));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(25);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0x4;
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.r[10] = rt.r[0];
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[9] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 24);
            abi.setRegNz(&rt.r[2], rt.r[2] >> 24);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x08021DE4);
            rt.r[1] = abi.read32(0x08021DE8);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x0, true);
            rt.r[8] = rt.r[0];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[7], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            if (!math.divSigned32Call(0x08021D8F)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(18);
            rt.r[4] = rt.r[8];
            rt.r[0] = abi.read32(0x08021DEC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            rt.r[6] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[2] = abi.read32(0x08021DF0);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[12] = rt.r[0];
            continue :blk 4;
        },3 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 17);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[1], 16));
            rt.cpuSub(null, rt.r[3], 0x27, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 6;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(13);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[2], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[4], true);
            rt.r[6] = abi.read32(0x08021DF4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[6], true);
            rt.r[0] +%= rt.r[12];
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(28);
            rt.r[0] = abi.read32(0x08021DEC);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = rt.r[9];
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.r[5] = abi.read32(0x08021DF0);
            rt.cpuAdd(&rt.r[1], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[6] = rt.r[10];
            abi.setRegNz(&rt.r[0], rt.r[6] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[1] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08021DF4);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[5] = abi.read32(rt.r[13] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[5] >> 4);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x28, true);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            continue :blk 6;
        },6 => {
            abi.fetches(11);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[13] +%= 0x4;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },7 => {
            abi.fetches(10);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 15));
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], rt.r[7], true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Return `1` if `(x, y)` has no unit, belongs to the active army, and is a Base (`0x0E`), Airport (`0x0A`), or Port (`0x0B`) (`0x08021E40`).
pub fn isTileOwnedBaseOrAirportOrPortNative(x: i16, y: i16) u8 {
    const ws = mem.cameraStateAddr();
    const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @as(u32, @bitCast(@as(i32, y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, x));
    if (mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_layer_off, cell)) != 0) return 0;
    const fog_overlay = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.fog_overlay_layer_off, cell));
    const owner_bits: u16 = fog_overlay & 0xE0;
    if (owner_bits != mem.readU16(types.addr.active_army_owner_mask)) return 0;
    const terrain = fog_overlay & 0x1F;
    return if (terrain == 0x0E or terrain == 0x0A or terrain == 0x0B) 1 else 0;
}

/// Return `1` in `r0` if `(i16(r0), i16(r1))` is an unoccupied active-army production facility (`0x08021E40`).
pub fn isTileOwnedBaseOrAirportOrPort() callconv(.c) void {
    if (!abi.enter(0x08021E40)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = isTileOwnedBaseOrAirportOrPortNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(27);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08021E8C);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[4] = abi.read32(0x08021E90);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[2] = abi.read32(0x08021E94);
            rt.cpuAdd(&rt.r[1], rt.r[3], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[4], 0xE0);
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            abi.setRegNz(&rt.r[2], 0x1F);
            abi.setRegNz(&rt.r[2], rt.r[2] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], 0x12, true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },2 => {
            abi.fetches(6);
            rt.r[0] = abi.read32(0x08021E98);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },5 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 7;
        },6 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },7 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[2], 0xB, true);
            if (!rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 6;
        },
        else => unreachable,
    }
}

/// Blink BG palette slot 14 (`0x0500_01C0`) every 40 frames (`0x08021EA4`).
pub fn animateBlinkPaletteSlot14Native() void {
    const frame = mem.readU32(types.addr.frame_gate_mask);
    const rem = frame % 0x28;
    if (rem == 0) {
        dma.cpuCopyAuto(types.addr.blink_pal_slot14_a, types.addr.pal_ram_slot14, 0x20);
    } else if (rem == 4) {
        dma.cpuCopyAuto(types.addr.blink_pal_slot14_b, types.addr.pal_ram_slot14, 0x20);
    }
}

/// Blink BG palette slot 14 on `frame_gate_mask % 40` (`0x08021EA4`).
pub fn animateBlinkPaletteSlot14() callconv(.c) void {
    if (!abi.enter(0x08021EA4)) return;
    if (comptime hal.config.is_native) {
        animateBlinkPaletteSlot14Native();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(8);
            abi.pushLr();
            rt.r[0] = abi.read32(0x08021EBC);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x28);
            if (!math.modUnsigned32Call(0x08021EB1)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08021ECC);
            rt.r[1] = abi.read32(0x08021ED0);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08021ECB)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x4, true);
            if (rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(3);
            continue :blk 7;
        },5 => {
            abi.fetches(3);
            continue :blk 7;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x08021EE4);
            rt.r[1] = abi.read32(0x08021EE8);
            abi.setRegNz(&rt.r[2], 0x20);
            if (!dma.copyAutoAbiCall(0x08021EDF)) return;
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Configure BG priorities, window shadows, and weather/fog blend registers (`0x08021FC8`).
pub fn configWeatherFogBlendRegsNative() void {
    mem.writeU8(types.addr.bg0_cnt_shadow, mem.readU8(types.addr.bg0_cnt_shadow) & 0xFC);
    mem.writeU8(types.addr.bg1_cnt_shadow, (mem.readU8(types.addr.bg1_cnt_shadow) & 0xFC) | 0x01);
    mem.writeU8(types.addr.bg2_cnt_shadow, (mem.readU8(types.addr.bg2_cnt_shadow) & 0xFC) | 0x02);
    mem.writeU8(types.addr.bg3_cnt_shadow, mem.readU8(types.addr.bg3_cnt_shadow) | 0x03);
    _ = callAbiPreservingLr(hw.clearWindowShadows, 0x08022001);
    mem.writeU8(types.addr.ui_blend_ctrl, (mem.readU8(types.addr.ui_blend_ctrl) & 0x3F) | 0x41);
    mem.writeU8(types.addr.ui_blend_ctrl +% 1, mem.readU8(types.addr.ui_blend_ctrl +% 1) | 0x18);
    const weather = mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.weather_off);
    if (weather == 1) {
        mem.writeU16(types.addr.co_fade_level_1e60, 8);
        mem.writeU16(types.addr.co_fade_inv_2f30, 0xA);
    } else {
        mem.writeU16(types.addr.co_fade_level_1e60, 6);
        mem.writeU16(types.addr.co_fade_inv_2f30, 0x10);
    }
    _ = callAbiPreservingLr(low_peel_3.func_080104D4, 0x08022065);
}

/// Configure BG priorities, window shadows, and weather/fog blend registers (`0x08021FC8`).
pub fn configWeatherFogBlendRegs() callconv(.c) void {
    if (!abi.enter(0x08021FC8)) return;
    if (comptime hal.config.is_native) {
        configWeatherFogBlendRegsNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(30);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08022034);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x08022038);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[4], 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[2] = abi.read32(0x0802203C);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            abi.setRegNz(&rt.r[0], 0x2);
            abi.setRegNz(&rt.r[1], rt.r[1] | rt.r[0]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[1]));
            rt.r[1] = abi.read32(0x08022040);
            abi.setRegNz(&rt.r[0], 0x3);
            rt.r[2] = abi.read8(rt.r[1] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[2]);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(hw.clearWindowShadows, 0x08022001)) return;
            continue :blk 1;
        },1 => {
            abi.fetches(21);
            rt.r[2] = abi.read32(0x08022044);
            abi.setRegNz(&rt.r[0], 0x3F);
            rt.r[3] = abi.read8(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[1], 0x40);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[4]);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[0], 0x8);
            rt.r[1] = abi.read8(rt.r[2] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.setRegNz(&rt.r[1], 0x10);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[1]);
            abi.write8(rt.r[2] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08022048);
            rt.cpuAdd(&rt.r[0], rt.r[0], types.BattleUiState.weather_off, true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (!rt.CPU_Z) {
                continue :blk 2;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802206C);
            abi.setRegNz(&rt.r[0], 0x6);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08022070);
            abi.setRegNz(&rt.r[0], 0x10);
            continue :blk 4;
        },3 => {
            abi.fetches(8);
            rt.r[1] = abi.read32(0x0802204C);
            abi.setRegNz(&rt.r[0], 0x8);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = abi.read32(0x08022050);
            abi.setRegNz(&rt.r[0], 0xA);
            continue :blk 4;
        },4 => {
            abi.fetches(5);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            if (!abi.call(low_peel_3.func_080104D4, 0x08022065)) return;
            continue :blk 5;
        },5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

/// Append one map-effect OAM sprite from `oam_desc_ptr` at map tile `(tile_x, tile_y)` (`0x0802222C`).
pub fn pushMapEffectOamSpriteNative(tile_x: i16, tile_y: i16, oam_desc_ptr: u32) void {
    const count = mem.readU16(types.addr.oam_debug_count_2f60);
    if (count >= 0x80) return;

    const ws = mem.cameraStateAddr();
    const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @as(u32, @bitCast(@as(i32, tile_y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, tile_x));
    const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws, 1) +% cell);
    const attr2_mask: u16 = if (fog == 0) 0x0FFF else 0xFFFF;
    const attr2_or: u16 = if (fog == 0) 0xD000 else 0x0000;

    const px_x: i16 = @truncate((@as(i32, tile_x) << 4) -% @as(i32, mem.readU16(ws +% types.CameraState.cam_px_x_off)));
    const px_y: i16 = @truncate((@as(i32, tile_y) << 4) -% @as(i32, mem.readU16(ws +% types.CameraState.cam_px_y_off)));
    const dst = types.addr.oam_attr_table +% (@as(u32, count) << 3);

    const d_attr0 = mem.readU16(oam_desc_ptr +% 2);
    const attr0_lo: u16 = @truncate(((d_attr0 & 0xFF) +% (@as(u16, @bitCast(px_y)) & 0xFF)) & 0xFF);
    mem.writeU16(dst +% 0, (d_attr0 & 0xFF00) +% attr0_lo);

    const d_attr1 = mem.readU16(oam_desc_ptr +% 4);
    const attr1_lo: u16 = @truncate(((d_attr1 & 0x1FF) +% (@as(u16, @bitCast(px_x)) & 0x1FF)) & 0x1FF);
    mem.writeU16(dst +% 2, (d_attr1 & 0xFE00) +% attr1_lo);

    const d_attr2 = mem.readU16(oam_desc_ptr +% 6);
    mem.writeU16(dst +% 4, ((d_attr2 +% 0x36) & attr2_mask) +% attr2_or);
    mem.writeU16(dst +% 6, 0);
    mem.writeU16(types.addr.oam_debug_count_2f60, count +% 1);
}

/// Append one map-effect OAM sprite from `r2` at `(i16(r0), i16(r1))` (`0x0802222C`).
pub fn pushMapEffectOamSprite() callconv(.c) void {
    if (!abi.enter(0x0802222C)) return;
    if (comptime hal.config.is_native) {
        pushMapEffectOamSpriteNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))), rt.r[2]);
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(22);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.cpuAdd(&rt.r[7], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[0], 0x0);
            rt.r[10] = rt.r[0];
            rt.r[2] = abi.read32(0x08022308);
            rt.r[12] = rt.r[2];
            rt.r[5] = abi.read32(0x0802230C);
            rt.r[9] = rt.r[5];
            rt.r[0] = abi.read16(rt.r[5] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            rt.cpuSub(null, rt.r[0], 0x80, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(9);
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(20);
            rt.r[0] = abi.read32(0x08022310);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[1] << 16);
            abi.setRegNz(&rt.r[3], rt.asrConst(rt.r[0], 16));
            abi.setRegNz(&rt.r[1], rt.r[3] << 1);
            rt.r[5] = abi.read32(0x08022314);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[1], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[1], 16));
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[4], true);
            rt.r[5] = abi.read32(0x08022318);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[5], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 3;
        },3 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802231C);
            rt.r[12] = rt.r[0];
            abi.setRegNz(&rt.r[1], 0xD0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 8);
            rt.r[10] = rt.r[1];
            continue :blk 4;
        },4 => {
            abi.fetches(61);
            abi.setRegNz(&rt.r[4], rt.r[4] << 4);
            rt.r[5] = abi.read16(rt.r[2] +% 0x4);
            rt.cpuSub(&rt.r[4], rt.r[4], rt.r[5], true);
            abi.setRegNz(&rt.r[1], rt.r[3] << 4);
            rt.r[2] = abi.read16(rt.r[2] +% 0x6);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.r[0] = rt.r[9];
            rt.r[2] = abi.read16(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[2] << 3);
            rt.r[0] = abi.read32(0x08022320);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[6] = abi.read16(rt.r[7] +% 0x2);
            abi.setRegNz(&rt.r[3], 0xFF);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[6]);
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.r[8] = rt.r[5];
            abi.setRegNz(&rt.r[5], 0xFF);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[6]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 16));
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[5]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.r[5] = abi.read16(rt.r[7] +% 0x4);
            abi.setRegNz(&rt.r[3], 0xFE);
            abi.setRegNz(&rt.r[3], rt.r[3] << 8);
            abi.setRegNz(&rt.r[3], rt.r[3] & rt.r[5]);
            rt.r[1] = abi.read32(0x08022324);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[5]);
            abi.setRegNz(&rt.r[4], rt.r[4] << 16);
            abi.setRegNz(&rt.r[4], rt.asrConst(rt.r[4], 16));
            abi.setRegNz(&rt.r[4], rt.r[4] & rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[3]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            rt.r[0] = abi.read16(rt.r[7] +% 0x6);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x36, true);
            rt.r[5] = rt.r[12];
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            rt.r[12] = rt.r[5];
            rt.r[0] = rt.r[10];
            rt.r[0] +%= rt.r[12];
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x2, true);
            abi.setRegNz(&rt.r[0], 0x0);
            abi.write16(rt.r[2] +% 0x0, @truncate(rt.r[0]));
            rt.r[1] = rt.r[9];
            rt.r[0] = abi.read16(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x1, true);
            abi.write16(rt.r[1] +% 0x0, @truncate(rt.r[0]));
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Emit OAM sprites for visible map-effect overlay entries in `addr.map_effect_overlay_list` (`0x08022328`).
pub fn drawActiveMapEffectOverlaysNative() void {
    const ws = mem.cameraStateAddr();
    const cam_px_x: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
    const cam_px_y: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
    const min_x: i16 = @bitCast(@as(u16, @truncate((@as(u32, @bitCast(if (cam_px_x < 0) cam_px_x +% 15 else cam_px_x)) << 12) >> 16)));
    const min_y: i16 = @bitCast(@as(u16, @truncate((@as(u32, @bitCast(if (cam_px_y < 0) cam_px_y +% 15 else cam_px_y)) << 12) >> 16)));
    const map_w: i32 = @as(i32, mem.readU16(ws +% types.CameraState.width_off)) - 1;
    const map_h: i32 = @as(i32, mem.readU16(ws +% types.CameraState.height_off)) - 1;
    const max_dx: i32 = if (@as(i32, min_x) + 14 == map_w) 14 else 15;
    const max_dy: i32 = if (@as(i32, min_y) + 9 == map_h) 9 else 10;

    var idx: i32 = 0;
    while (idx <= 0x5B) : (idx += 1) {
        const entry = types.addr.map_effect_overlay_list +% (@as(u32, @intCast(idx)) << 2);
        const b0 = mem.readU8(entry +% 0);
        if (b0 == 0xFF) break;
        const ex: i32 = mem.readU8(entry +% 1);
        if (ex < @as(i32, min_x) or ex > @as(i32, min_x) + max_dx) continue;
        const ey: i32 = mem.readU8(entry +% 2);
        if (ey < @as(i32, min_y) or ey > @as(i32, min_y) + max_dy) continue;

        const kind = b0 & 0x1F;
        const slot_off: u32 = @as(u32, b0 & 0xE0) >> 3;
        const desc_ptr: ?u32 = switch (kind) {
            0x06 => mem.readU32(types.addr.map_effect_oam_city +% slot_off),
            0x0A => mem.readU32(types.addr.map_effect_oam_base +% slot_off),
            0x0B => mem.readU32(types.addr.map_effect_oam_airport +% slot_off),
            0x0E => blk: {
                const ws_cur = mem.cameraStateAddr();
                const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_cur, @intCast(ey))));
                const cell: u32 = @bitCast(row_off +% ex);
                const fog = mem.readU8(types.MapWorkspace.fogLayerAddr(ws_cur, 1) +% cell);
                break :blk if (fog == 0)
                    mem.readU32(types.addr.map_effect_oam_port)
                else
                    mem.readU32(types.addr.map_effect_oam_port +% slot_off);
            },
            0x08 => blk: {
                const army: i32 = (b0 & 0xE0) >> 5;
                const base_off: i32 = (army - 1) << 2;
                const off: i32 = if (army == 0)
                    base_off - 0x10
                else blk2: {
                    const ent = mem.entitySlotAddr(mem.entityTableBase(), @intCast(army));
                    const army_id: i32 = mem.readU8(ent +% @offsetOf(types.UnitEntity, "army_id"));
                    break :blk2 base_off +% ((army_id - 1) << 4);
                };
                break :blk mem.readU32(types.addr.map_effect_oam_hq +% @as(u32, @bitCast(off)));
            },
            else => null,
        };
        if (desc_ptr) |dp| {
            pushMapEffectOamSpriteNative(@intCast(ex), @intCast(ey), dp);
        }
    }
}

/// Emit OAM sprites for visible map-effect overlays (`0x08022328`).
pub fn drawActiveMapEffectOverlays() callconv(.c) void {
    if (!abi.enter(0x08022328)) return;
    if (comptime hal.config.is_native) {
        drawActiveMapEffectOverlaysNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {
        0 => {
            abi.fetches(14);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[10];
            rt.r[6] = rt.r[9];
            rt.r[5] = rt.r[8];
            pushRegs(&.{ 5, 6, 7 });
            rt.r[13] -%= 0xC;
            rt.r[0] = abi.read32(0x080223DC);
            rt.r[3] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[1]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },
        1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[6], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[3] +% rt.r[6]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },
        2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 1;
        },
        3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },
        4 => {
            abi.fetches(16);
            abi.setRegNz(&rt.r[0], rt.r[0] << 12);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.write32(rt.r[13] +% 0x0, rt.r[0]);
            abi.setRegNz(&rt.r[1], 0xA);
            rt.r[10] = rt.r[1];
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xE, true);
            rt.r[1] = abi.read16(rt.r[3] +% 0x0);
            rt.cpuSub(&rt.r[1], rt.r[1], 0x1, true);
            abi.write32(rt.r[13] +% 0x4, rt.r[2]);
            rt.cpuSub(null, rt.r[0], rt.r[1], true);
            if (!rt.CPU_Z) {
                continue :blk 6;
            }
            continue :blk 5;
        },
        5 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[2], 0xE);
            abi.write32(rt.r[13] +% 0x0, rt.r[2]);
            continue :blk 6;
        },
        6 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.r[4] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[0], 16));
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x9, true);
            rt.r[2] = abi.read16(rt.r[3] +% 0x2);
            rt.cpuSub(&rt.r[2], rt.r[2], 0x1, true);
            abi.write32(rt.r[13] +% 0x8, rt.r[0]);
            rt.cpuSub(null, rt.r[1], rt.r[2], true);
            if (!rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },
        7 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[6], 0x9);
            rt.r[10] = rt.r[6];
            continue :blk 8;
        },
        8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[2], 0x0);
            abi.setRegNz(&rt.r[7], 0xE0);
            rt.r[0] = abi.read32(0x080223E0);
            rt.r[9] = rt.r[0];
            continue :blk 9;
        },
        9 => {
            abi.fetches(11);
            rt.r[1] = abi.read32(0x080223E4);
            abi.setRegNz(&rt.r[2], rt.r[2] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 14));
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[1], true);
            rt.r[3] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.r[8] = rt.r[2];
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (!rt.CPU_Z) {
                continue :blk 11;
            }
            continue :blk 10;
        },
        10 => {
            abi.fetches(3);
            continue :blk 12;
        },
        11 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x4);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.r[5] = abi.read8(rt.r[1] +% 0x1);
            rt.cpuSub(null, rt.r[0], rt.r[5], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 14;
            }
            continue :blk 13;
        },
        12 => {
            abi.fetches(10);
            rt.r[13] +%= 0xC;
            popRegsSeq(&.{ 3, 4, 5 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            rt.r[10] = rt.r[5];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        13 => {
            abi.fetches(3);
            continue :blk 15;
        },
        14 => {
            abi.fetches(6);
            rt.r[6] = abi.read32(rt.r[13] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[6], true);
            rt.cpuSub(null, rt.r[5], rt.r[0], true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 17;
            }
            continue :blk 16;
        },
        15 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x80);
            abi.setRegNz(&rt.r[0], rt.r[0] << 9);
            rt.r[0] +%= rt.r[8];
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.cpuSub(null, rt.r[0], 0x5B, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 18;
        },
        16 => {
            abi.fetches(3);
            continue :blk 15;
        },
        17 => {
            abi.fetches(7);
            rt.r[2] = abi.read32(rt.r[13] +% 0x8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[2], 16));
            rt.r[4] = abi.read8(rt.r[1] +% 0x2);
            rt.cpuSub(null, rt.r[0], rt.r[4], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 19;
        },
        18 => {
            abi.fetches(3);
            continue :blk 9;
        },
        19 => {
            abi.fetches(5);
            rt.r[0] +%= rt.r[10];
            rt.cpuSub(null, rt.r[4], rt.r[0], true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 20;
        },
        20 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0x1F);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if (rt.CPU_Z) {
                continue :blk 22;
            }
            continue :blk 21;
        },
        21 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xA, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 24;
            }
            continue :blk 23;
        },
        22 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08022444);
            continue :blk 25;
        },
        23 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x6, true);
            if (rt.CPU_Z) {
                continue :blk 27;
            }
            continue :blk 26;
        },
        24 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if (rt.CPU_Z) {
                continue :blk 29;
            }
            continue :blk 28;
        },
        25 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 3);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 30;
        },
        26 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x8, true);
            if (rt.CPU_Z) {
                continue :blk 32;
            }
            continue :blk 31;
        },
        27 => {
            abi.fetches(4);
            rt.r[0] = abi.read32(0x08022400);
            continue :blk 25;
        },
        28 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xE, true);
            if ((!rt.CPU_Z and rt.CPU_N == rt.CPU_V)) {
                continue :blk 34;
            }
            continue :blk 33;
        },
        29 => {
            abi.fetches(16);
            rt.r[0] = abi.read32(0x0802242C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[2], rt.r[4] << 1);
            rt.r[6] = abi.read32(0x08022430);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[5], true);
            rt.r[2] = abi.read32(0x08022434);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 36;
            }
            continue :blk 35;
        },
        30 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(pushMapEffectOamSprite, 0x0802245D)) return;
            continue :blk 37;
        },
        31 => {
            abi.fetches(3);
            continue :blk 15;
        },
        32 => {
            abi.fetches(11);
            rt.r[6] = abi.read32(0x0802248C);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[3]);
            abi.setRegNz(&rt.r[1], rt.r[1] << 24);
            abi.setRegNz(&rt.r[2], rt.r[1] >> 29);
            rt.cpuSub(&rt.r[0], rt.r[2], 0x1, true);
            abi.setRegNz(&rt.r[3], rt.r[0] << 2);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 39;
            }
            continue :blk 38;
        },
        33 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if (rt.CPU_Z) {
                continue :blk 41;
            }
            continue :blk 40;
        },
        34 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0xFF, true);
            if (rt.CPU_Z) {
                continue :blk 12;
            }
            continue :blk 42;
        },
        35 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[7], 0x0, true);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 3);
            rt.r[0] +%= rt.r[9];
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            continue :blk 30;
        },
        36 => {
            abi.fetches(5);
            rt.r[6] = rt.r[9];
            rt.r[2] = abi.read32(rt.r[6] +% 0x0);
            continue :blk 30;
        },
        37 => {
            abi.fetches(3);
            continue :blk 15;
        },
        38 => {
            abi.fetches(12);
            rt.r[0] = abi.read32(0x08022490);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1A);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 4);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            continue :blk 43;
        },
        39 => {
            abi.fetches(4);
            rt.cpuAdd(&rt.r[0], rt.r[3], 0x0, true);
            rt.cpuSub(&rt.r[0], rt.r[0], 0x10, true);
            continue :blk 43;
        },
        40 => {
            abi.fetches(3);
            continue :blk 15;
        },
        41 => {
            abi.fetches(3);
            rt.r[0] = abi.read32(0x08022460);
            continue :blk 25;
        },
        42 => {
            abi.fetches(3);
            continue :blk 15;
        },
        43 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[6], rt.r[0], true);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            if (!abi.call(pushMapEffectOamSprite, 0x080224A5)) return;
            continue :blk 15;
        },
        else => unreachable,
    }
}

/// Animate capture-flag palette slots (`0x32A..0x38A`) and VRAM tile frames (`0x0601_13C0`) (`0x080224E0`).
pub fn animateCaptureFlagPaletteAndTilesNative() void {
    const frame = mem.readU32(types.addr.frame_gate_mask);
    const pal_idx = (frame >> 2) & 0xF;
    const flag_val = mem.readU8(types.addr.capture_flag_anim_frames +% pal_idx);
    const pal_src: ?u32 = if (flag_val == 1)
        types.addr.capture_flag_pal_a
    else if (flag_val == 2)
        types.addr.capture_flag_pal_b
    else
        null;
    if (pal_src) |src| {
        const slots = [_]struct { slot: u32, ret1: u32, ret2: u32 }{
            .{ .slot = 0x32A, .ret1 = 0x08022515, .ret2 = 0x08022555 },
            .{ .slot = 0x34A, .ret1 = 0x0802251F, .ret2 = 0x0802255F },
            .{ .slot = 0x36A, .ret1 = 0x08022529, .ret2 = 0x08022569 },
            .{ .slot = 0x38A, .ret1 = 0x08022533, .ret2 = 0x08022573 },
        };
        for (slots) |s| {
            rt.r[0] = src;
            rt.r[1] = s.slot;
            rt.r[2] = 2;
            _ = callAbiPreservingLr(dma.copyPaletteShadowAndHw, if (flag_val == 1) s.ret1 else s.ret2);
        }
    }
    const q: i32 = @divTrunc(@as(i32, @bitCast(frame)), 20);
    const tile_frame: i32 = @rem(q, 4);
    const tile_src = types.addr.capture_flag_tiles +% @as(u32, @bitCast(tile_frame << 7));
    dma.cpuCopyAuto(tile_src, types.addr.vram_capture_flag_dst, 0x80);
}

/// Animate capture-flag palette slots and VRAM tile frames (`0x080224E0`).
pub fn animateCaptureFlagPaletteAndTiles() callconv(.c) void {
    if (!abi.enter(0x080224E0)) return;
    if (comptime hal.config.is_native) {
        animateCaptureFlagPaletteAndTilesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(13);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08022500);
            rt.r[0] = abi.read32(0x08022504);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[1], 0xF);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x08022534);
            rt.r[1] = abi.read32(0x08022538);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022515)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x1, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 5;
            }
            continue :blk 4;
        },3 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x0802253C);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802251F)) return;
            continue :blk 6;
        },4 => {
            abi.fetches(4);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 8;
            }
            continue :blk 7;
        },5 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x080225B4);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[1], 0x14);
            if (!bios.divSwiCall(0x0802257D)) return;
            continue :blk 9;
        },6 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08022540);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022529)) return;
            continue :blk 10;
        },7 => {
            abi.fetches(3);
            continue :blk 5;
        },8 => {
            abi.fetches(8);
            rt.r[4] = abi.read32(0x080225A0);
            rt.r[1] = abi.read32(0x080225A4);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022555)) return;
            continue :blk 11;
        },9 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[1], rt.r[0], 0x0, true);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 13;
            }
            continue :blk 12;
        },10 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x08022544);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022533)) return;
            continue :blk 14;
        },11 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080225A8);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802255F)) return;
            continue :blk 15;
        },12 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[1], 0x3, true);
            continue :blk 13;
        },13 => {
            abi.fetches(12);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 2));
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuSub(&rt.r[0], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 7);
            rt.r[1] = abi.read32(0x080225B8);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = abi.read32(0x080225BC);
            abi.setRegNz(&rt.r[2], 0x80);
            if (!dma.copyAutoAbiCall(0x08022599)) return;
            continue :blk 16;
        },14 => {
            abi.fetches(3);
            continue :blk 5;
        },15 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080225AC);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022569)) return;
            continue :blk 17;
        },16 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },17 => {
            abi.fetches(7);
            rt.r[1] = abi.read32(0x080225B0);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x0, true);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x08022573)) return;
            continue :blk 5;
        },
        else => unreachable,
    }
}

/// Update animated army status palette entries for armies 1..4 (`0x080225C0`).
pub fn updateArmyStatusPalettesNative() void {
    const frame_slot: u32 = (mem.readU32(types.addr.frame_gate_mask) >> 2) & 0xF;
    const entity_base = mem.entityTableBase();
    var army: u16 = 1;
    while (army <= 4) : (army += 1) {
        const ent = mem.entitySlotAddr(entity_base, army);
        if (mem.readU8(ent +% @offsetOf(types.UnitEntity, "controller_type")) == 0) continue;
        const active_flag = mem.readU8(ent +% @offsetOf(types.UnitEntity, "active_flag"));
        const pal_src = if (active_flag == 0)
            types.addr.army_status_blink_pal
        else
            types.addr.army_status_blink_pal +% (frame_slot << 1);
        const pal_slot: u16 = ((army +% 0xB) << 5) +% 0x12;
        rt.r[0] = pal_src;
        rt.r[1] = pal_slot;
        rt.r[2] = 2;
        _ = callAbiPreservingLr(dma.copyPaletteShadowAndHw, if (active_flag == 0) @as(u32, 0x0802262D) else 0x0802260B);
    }
}

/// Update animated army status palette entries for armies 1..4 (`0x080225C0`).
pub fn updateArmyStatusPalettes() callconv(.c) void {
    if (!abi.enter(0x080225C0)) return;
    if (comptime hal.config.is_native) {
        updateArmyStatusPalettesNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(9);
            pushRegs(&.{ 4, 5, 14 });
            rt.r[0] = abi.read32(0x0802260C);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[5], rt.r[0] >> 2);
            abi.setRegNz(&rt.r[0], 0xF);
            abi.setRegNz(&rt.r[5], rt.r[5] & rt.r[0]);
            abi.setRegNz(&rt.r[4], 0x1);
            continue :blk 1;
        },1 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08022610);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[4]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 3;
            }
            continue :blk 2;
        },2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[4] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(state.func_0801BFD0, 0x080225E7)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(7);
            rt.cpuAdd(&rt.r[0], rt.r[4], 0x1, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[4], 0x4, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 5;
        },4 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 7;
            }
            continue :blk 6;
        },5 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4, 5 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },6 => {
            abi.fetches(5);
            rt.cpuAdd(&rt.r[0], rt.r[5], 0x0, true);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 7;
            }
            continue :blk 8;
        },7 => {
            abi.fetches(12);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            rt.r[0] = abi.read32(0x0802263C);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802262D)) return;
            continue :blk 3;
        },8 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[0], rt.r[0] << 1);
            rt.r[1] = abi.read32(0x08022614);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.cpuAdd(&rt.r[1], rt.r[4], 0x0, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0xB, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 5);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 16);
            abi.setRegNz(&rt.r[2], 0x2);
            if (!abi.call(dma.copyPaletteShadowAndHw, 0x0802260B)) return;
            continue :blk 9;
        },9 => {
            abi.fetches(3);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Decompress standard ROM map tiles or load custom Design Map tiles for `tile_id` (`0x08022640`).
pub fn openTileInfoScreenOrMapTilesNative(tile_id: u16) void {
    if ((tile_id -% 0xA4) > 0xB) {
        rt.r[0] = 0xA14;
        _ = callAbiPreservingLr(low_peel_3.func_08012D8C, 0x08022677);
        _ = callAbiPreservingLr(low_peel_2.func_080395A8, 0x0802267B);
        rt.r[0] = mem.readU32(types.addr.tile_info_table +% @as(u32, tile_id) *% types.tile_info_stride +% 4);
        rt.r[1] = mem.readU32(types.addr.tile_info_proc_ptr);
        _ = callAbiPreservingLr(bios.func_080796DC, 0x08022691);
    } else {
        rt.r[0] = 0xE5 << 3;
        _ = callAbiPreservingLr(low_peel_3.func_08012D8C, 0x08022659);
        _ = callAbiPreservingLr(low_peel_2.func_080395A8, 0x0802265D);
        rt.r[1] = mem.readU32(types.addr.tile_info_proc_ptr);
        rt.r[0] = 8;
        _ = callAbiPreservingLr(low_peel_10.func_0801AC1C, 0x08022667);
    }
}

/// Load ROM or custom Design Map tiles for `u16(r0)` (`0x08022640`).
pub fn openTileInfoScreenOrMapTiles() callconv(.c) void {
    if (!abi.enter(0x08022640)) return;
    if (comptime hal.config.is_native) {
        openTileInfoScreenOrMapTilesNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            pushRegs(&.{ 4, 14 });
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[4], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08022668);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((rt.CPU_C and !rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(5);
            rt.r[0] = abi.read32(0x08022698);
            if (!abi.call(low_peel_3.func_08012D8C, 0x08022677)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], 0xE5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 3);
            if (!abi.call(low_peel_3.func_08012D8C, 0x08022659)) return;
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_080395A8, 0x0802267B)) return;
            continue :blk 5;
        },4 => {
            abi.fetches(4);
            if (!abi.call(low_peel_2.func_080395A8, 0x0802265D)) return;
            continue :blk 6;
        },5 => {
            abi.fetches(13);
            rt.r[1] = abi.read32(0x0802269C);
            abi.setRegNz(&rt.r[0], rt.r[4] << 4);
            rt.cpuSub(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x4, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read32(rt.r[0] +% 0x0);
            rt.r[1] = abi.read32(0x080226A0);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            if (!abi.call(bios.func_080796DC, 0x08022691)) return;
            continue :blk 7;
        },6 => {
            abi.fetches(7);
            rt.r[0] = abi.read32(0x0802266C);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x8);
            if (!abi.call(low_peel_10.func_0801AC1C, 0x08022667)) return;
            continue :blk 8;
        },7 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },8 => {
            abi.fetches(3);
            continue :blk 7;
        },
        else => unreachable,
    }
}

/// Return category/tileset byte (`+0x1C`) from `tile_info_table` or custom Design Map record (`0x08022814`).
pub fn getTileInfoCategoryByteNative(tile_id: u16) u8 {
    if ((tile_id -% 0xA4) <= 0xB) {
        rt.r[0] = @as(u8, @truncate(tile_id +% 0x5C));
        _ = callAbiPreservingLr(campaign.func_0803F148, 0x08022849);
        return @truncate(rt.r[0]);
    }
    return mem.readU8(types.addr.tile_info_table +% @as(u32, tile_id) *% types.tile_info_stride +% 0x1C);
}

/// Return category/tileset byte in `r0` for map `u16(r0)` (`0x08022814`).
pub fn getTileInfoCategoryByte() callconv(.c) void {
    if (!abi.enter(0x08022814)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getTileInfoCategoryByteNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08022834);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(campaign.func_0803F148, 0x08022849)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(9);
            rt.r[0] = abi.read32(0x08022838);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x1C);
            continue :blk 4;
        },3 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            continue :blk 4;
        },4 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Return map param/name pointer word (`+0x18`) from `tile_info_table` or custom Design Map record (`0x08022850`).
pub fn getTileInfoParamWordNative(tile_id: u16) u32 {
    if ((tile_id -% 0xA4) <= 0xB) {
        rt.r[0] = @as(u8, @truncate(tile_id +% 0x5C));
        _ = callAbiPreservingLr(low_peel_2.func_0803F128, 0x08022885);
        return rt.r[0];
    }
    return mem.readU32(types.addr.tile_info_table +% @as(u32, tile_id) *% types.tile_info_stride +% 0x18);
}

/// Return map param/name pointer word in `r0` for map `u16(r0)` (`0x08022850`).
pub fn getTileInfoParamWord() callconv(.c) void {
    if (!abi.enter(0x08022850)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = getTileInfoParamWordNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(10);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 16);
            rt.r[1] = abi.read32(0x08022870);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            rt.cpuSub(null, rt.r[0], 0xB, true);
            if ((!rt.CPU_C or rt.CPU_Z)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x5C, true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 24);
            if (!abi.call(low_peel_2.func_0803F128, 0x08022885)) return;
            continue :blk 3;
        },2 => {
            abi.fetches(10);
            rt.r[0] = abi.read32(0x08022874);
            abi.setRegNz(&rt.r[1], rt.r[2] << 4);
            rt.cpuSub(&rt.r[1], rt.r[1], rt.r[2], true);
            abi.setRegNz(&rt.r[1], rt.r[1] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x18, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            rt.r[0] = abi.read32(rt.r[1] +% 0x0);
            continue :blk 3;
        },3 => {
            abi.fetches(4);
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },
        else => unreachable,
    }
}

/// Mark `unit_idx` hidden (`status_hidden_mask`) and subtract its fog vision if fog is active (`0x08023908`).
pub fn hideUnitAndRemoveVisionNative(unit_idx: u8) void {
    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    mem.writeU8(uptr +% @offsetOf(types.UnitRecord, "status"), mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) | types.UnitRecord.status_hidden_mask);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) != 0) {
        applyUnitVisionNative(unit_idx, 0xFF);
    }
}

/// Mark `u8(r0)` hidden and subtract its fog vision if fog is enabled (`0x08023908`).
pub fn hideUnitAndRemoveVision() callconv(.c) void {
    if (!abi.enter(0x08023908)) return;
    if (comptime hal.config.is_native) {
        hideUnitAndRemoveVisionNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(19);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08023938);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] | rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x0802393C);
            rt.r[0] = abi.read8(rt.r[0] +% types.BattleUiState.fog_enabled_off);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x1);
            rt.cpuSub(&rt.r[1], 0, rt.r[1], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            if (!abi.call(applyUnitVision, 0x08023935)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Clear `status_hidden_mask` on `unit_idx` and add its fog vision if fog is active (`0x08023940`).
pub fn revealUnitAndAddVisionNative(unit_idx: u8) void {
    const uptr = mem.unitRecordAddr(mem.unitListBase(), unit_idx);
    mem.writeU8(uptr +% @offsetOf(types.UnitRecord, "status"), mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status")) & ~types.UnitRecord.status_hidden_mask);
    if (mem.readU8(types.addr.battle_ui_state +% types.BattleUiState.fog_enabled_off) != 0) {
        applyUnitVisionNative(unit_idx, 1);
    }
}

/// Clear `status_hidden_mask` on `u8(r0)` and add its fog vision if fog is enabled (`0x08023940`).
pub fn revealUnitAndAddVision() callconv(.c) void {
    if (!abi.enter(0x08023940)) return;
    if (comptime hal.config.is_native) {
        revealUnitAndAddVisionNative(@truncate(rt.r[0]));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(19);
            abi.pushLr();
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[2], rt.r[0] >> 24);
            rt.r[1] = abi.read32(0x08023970);
            abi.setRegNz(&rt.r[0], rt.r[2] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.r[1] = abi.read32(rt.r[1] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0xFD);
            rt.r[3] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[3]);
            abi.write8(rt.r[1] +% 0x1, @truncate(rt.r[0]));
            rt.r[0] = abi.read32(0x08023974);
            rt.r[0] = abi.read8(rt.r[0] +% types.BattleUiState.fog_enabled_off);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },2 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            abi.setRegNz(&rt.r[1], 0x1);
            if (!abi.call(applyUnitVision, 0x0802396B)) return;
            continue :blk 1;
        },
        else => unreachable,
    }
}

/// Return `1` if `(x, y)` is occupied by a unit whose army entity has `(flags_1c & 2) != 0`, else `0` (`0x08023BA0`).
pub fn hasAlliedUnitAtTileNative(x: i16, y: i16) u8 {
    const ws = mem.cameraStateAddr();
    const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws, @as(u32, @bitCast(@as(i32, y))))));
    const cell: u32 = @bitCast(row_off +% @as(i32, x));
    const occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws, types.MapWorkspace.unit_occupancy_layer_off, cell));
    if (occ == 0) return 0;
    const ent = mem.entitySlotAddr(mem.entityTableBase(), (@as(u32, occ) >> 6) +% 1);
    return if ((mem.readU8(ent +% @offsetOf(types.UnitEntity, "flags_1c")) & 2) != 0) 1 else 0;
}

/// Return `1` in `r0` if `(i16(r0), i16(r1))` has an allied unit (`0x08023BA0`).
pub fn hasAlliedUnitAtTile() callconv(.c) void {
    if (!abi.enter(0x08023BA0)) return;
    if (comptime hal.config.is_native) {
        rt.r[0] = hasAlliedUnitAtTileNative(@bitCast(@as(u16, @truncate(rt.r[0]))), @bitCast(@as(u16, @truncate(rt.r[1]))));
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(21);
            pushRegs(&.{ 4, 14 });
            rt.r[2] = abi.read32(0x08023BE4);
            rt.r[3] = abi.read32(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[1] << 16);
            abi.setRegNz(&rt.r[1], rt.asrConst(rt.r[1], 15));
            rt.r[4] = abi.read32(0x08023BE8);
            rt.cpuAdd(&rt.r[2], rt.r[3], rt.r[4], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 16);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 16));
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[0], true);
            rt.r[1] = abi.read32(0x08023BEC);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[1], true);
            rt.cpuAdd(&rt.r[3], rt.r[3], rt.r[0], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x0);
            abi.setRegNz(&rt.r[1], rt.r[3] << 16);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(4);
            abi.setRegNz(&rt.r[0], 0x0);
            continue :blk 3;
        },2 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[1] >> 22);
            rt.r[0] = abi.read32(0x08023BF0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            abi.setRegNz(&rt.r[1], rt.r[1] *% rt.r[0]);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x68, true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1C);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 4;
            }
            continue :blk 1;
        },3 => {
            abi.fetches(5);
            popRegsSeq(&.{ 4 });
            popRegsSeq(&.{ 1 });
            rt.r[15] = rt.r[1];
            rt.recompReturn(rt.r[1]);
            return;
        },4 => {
            abi.fetches(3);
            abi.setRegNz(&rt.r[0], 0x1);
            continue :blk 3;
        },
        else => unreachable,
    }
}

/// Sync camera scroll/fog layers, rebuild unit occupancy & visibility layers, and redraw viewport tiles (`0x08023EDC`).
pub fn refreshMapFogAndDisplayNative() void {
    const ws = mem.cameraStateAddr();
    const px_x: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_x_off)));
    const px_y: i32 = @as(i16, @bitCast(mem.readU16(ws +% types.CameraState.cam_px_y_off)));
    const cam_x: i16 = @truncate((if (px_x < 0) px_x +% 15 else px_x) >> 4);
    const cam_y: i16 = @truncate((if (px_y < 0) px_y +% 15 else px_y) >> 4);
    mem.writeU16(ws +% 0x0C, @bitCast(cam_x));
    mem.writeU16(ws +% 0x0E, @bitCast(cam_y));
    mem.writeU16(ws +% types.CameraState.prev_cam_px_x_off, @bitCast(@as(i16, @truncate(px_x))));
    mem.writeU16(ws +% types.CameraState.prev_cam_px_y_off, @bitCast(@as(i16, @truncate(px_y))));

    syncCameraScrollRegistersNative();
    rebuildAllFogLayersNative();

    const ws_after = mem.cameraStateAddr();
    const width: i32 = @intCast(mem.readU16(ws_after +% types.CameraState.width_off));
    const height: i32 = @intCast(mem.readU16(ws_after +% types.CameraState.height_off));
    var y: i32 = 0;
    while (y < height) : (y += 1) {
        const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_after, @intCast(y))));
        var x: i32 = 0;
        while (x < width) : (x += 1) {
            const cell: u32 = @bitCast(row_off +% x);
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_layer_off, cell), 0);
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_occupancy_layer_off, cell), 0);
        }
    }

    const unit_list = mem.unitListBase();
    const entity_base = mem.entityTableBase();
    const active_army = mem.readU16(types.addr.active_cursor_state);
    const active_ctrl = mem.readU8(mem.entitySlotAddr(entity_base, active_army) +% @offsetOf(types.UnitEntity, "controller_type"));

    var unit_idx: u16 = 1;
    while (unit_idx <= 0xFF) : (unit_idx += 1) {
        const uptr = mem.unitRecordAddr(unit_list, unit_idx);
        if (mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type")) == 0) continue;
        const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
        if ((status & (types.UnitRecord.status_hidden_mask | types.UnitRecord.status_spotted_mask)) == types.UnitRecord.status_hidden_mask) continue;

        const ux = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const uy = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_after, uy)));
        const cell: u32 = @bitCast(row_off +% @as(i32, ux));
        const existing_occ = mem.readU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_occupancy_layer_off, cell));
        if (existing_occ != 0) {
            const occ_uptr = mem.unitRecordAddr(unit_list, existing_occ);
            if ((mem.readU8(occ_uptr +% @offsetOf(types.UnitRecord, "status")) & types.UnitRecord.status_spotted_mask) == 0) continue;
        }
        mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_occupancy_layer_off, cell), @truncate(unit_idx));

        if ((status & types.UnitRecord.status_hidden_mask) == 0) {
            if (active_ctrl != 2) {
                if (mem.readU8(types.MapWorkspace.fogLayerAddr(ws_after, 0) +% cell) == 0) continue;
            }
            mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_layer_off, cell), @truncate(unit_idx));
        }
    }

    unit_idx = 1;
    while (unit_idx <= 0xFF) : (unit_idx += 1) {
        const uptr = mem.unitRecordAddr(unit_list, unit_idx);
        if (mem.readU8(uptr +% @offsetOf(types.UnitRecord, "unit_type")) == 0) continue;
        const status = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "status"));
        if ((status & types.UnitRecord.status_hidden_mask) != 0) continue;
        if (active_ctrl == 2) continue;

        const ux = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_x"));
        const uy = mem.readU8(uptr +% @offsetOf(types.UnitRecord, "tile_y"));
        const vis = battle.isUnitVisibleWithAlliesNative(uptr, ux, uy);
        const row_off: i32 = @intCast(mem.readU16(types.MapWorkspace.rowEntryAddr(ws_after, uy)));
        const cell: u32 = @bitCast(row_off +% @as(i32, ux));
        if (vis != 0 and mem.readU8(types.MapWorkspace.fogLayerAddr(ws_after, 0) +% cell) != 0) continue;
        mem.writeU8(types.MapWorkspace.tileAddrU8(ws_after, types.MapWorkspace.unit_layer_off, cell), 0);
    }

    redrawFullViewportTerrainNative();
    _ = callAbiPreservingLr(refreshViewportTerrainTiles, 0x080240BF);
    _ = callAbiPreservingLr(refreshViewportOverlayTiles, 0x080240C3);
}

/// Sync camera scroll, rebuild fog and unit layers, and refresh viewport (`0x08023EDC`).
pub fn refreshMapFogAndDisplay() callconv(.c) void {
    if (!abi.enter(0x08023EDC)) return;
    if (comptime hal.config.is_native) {
        refreshMapFogAndDisplayNative();
        abi.retLr();
        return;
    }
    blk: switch (@as(u32, 0)) {0 => {
            abi.fetches(12);
            pushRegs(&.{ 4, 5, 6, 7, 14 });
            rt.r[7] = rt.r[9];
            rt.r[6] = rt.r[8];
            pushRegs(&.{ 6, 7 });
            rt.r[4] = abi.read32(0x080240D0);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            abi.setRegNz(&rt.r[2], 0x4);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[2]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 1;
            }
            continue :blk 2;
        },1 => {
            abi.fetches(8);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write16(rt.r[1] +% 0xC, @truncate(rt.r[0]));
            abi.setRegNz(&rt.r[3], 0x6);
            rt.r[0] = rt.sext16(abi.read16(rt.r[1] +% rt.r[3]));
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 4;
            }
            continue :blk 3;
        },2 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 1;
        },3 => {
            abi.fetches(3);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0xF, true);
            continue :blk 4;
        },4 => {
            abi.fetches(10);
            abi.setRegNz(&rt.r[0], rt.asrConst(rt.r[0], 4));
            abi.write16(rt.r[1] +% 0xE, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x4);
            abi.write16(rt.r[1] +% 0x8, @truncate(rt.r[0]));
            rt.r[0] = abi.read16(rt.r[1] +% 0x6);
            abi.write16(rt.r[1] +% 0xA, @truncate(rt.r[0]));
            if (!abi.call(syncCameraScrollRegisters, 0x08023F11)) return;
            continue :blk 5;
        },5 => {
            abi.fetches(4);
            if (!abi.call(rebuildAllFogLayers, 0x08023F15)) return;
            continue :blk 6;
        },6 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[1], 0x0);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 8;
            }
            continue :blk 7;
        },7 => {
            abi.fetches(4);
            rt.r[8] = rt.r[4];
            rt.r[9] = rt.r[8];
            continue :blk 9;
        },8 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[3] = abi.read32(0x080240DC);
            rt.r[12] = rt.r[3];
            abi.setRegNz(&rt.r[7], 0xC);
            continue :blk 10;
        },9 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[2], 0x0);
            rt.r[7] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[7], rt.r[1], 0x1, true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N == rt.CPU_V)) {
                continue :blk 12;
            }
            continue :blk 11;
        },10 => {
            abi.fetches(8);
            rt.r[0] = rt.r[12];
            rt.r[4] = abi.read32(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[4], true);
            rt.r[0] = abi.read8(rt.r[3] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 13;
        },11 => {
            abi.fetches(8);
            rt.r[4] = rt.r[9];
            abi.setRegNz(&rt.r[3], rt.r[1] << 1);
            rt.r[6] = abi.read32(0x080240D4);
            abi.setRegNz(&rt.r[5], 0x0);
            rt.r[0] = abi.read32(0x080240D8);
            rt.r[12] = rt.r[0];
            continue :blk 15;
        },12 => {
            abi.fetches(8);
            rt.cpuAdd(&rt.r[1], rt.r[7], 0x0, true);
            rt.r[2] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x2);
            rt.cpuSub(null, rt.r[1], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 9;
            }
            continue :blk 8;
        },13 => {
            abi.fetches(7);
            abi.setRegNz(&rt.r[0], 0x6);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 16;
        },14 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[7], rt.r[7], 0xC, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 10;
            }
            continue :blk 17;
        },15 => {
            abi.fetches(23);
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.cpuAdd(&rt.r[1], rt.r[1], 0x12, true);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.r[1] = abi.read32(rt.r[4] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[1] +%= rt.r[12];
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[0], true);
            abi.write8(rt.r[1] +% 0x0, @truncate(rt.r[5]));
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x1, true);
            rt.r[0] = abi.read32(rt.r[4] +% 0x0);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[2], rt.r[0], true);
            if ((rt.CPU_N != rt.CPU_V)) {
                continue :blk 15;
            }
            continue :blk 12;
        },16 => {
            abi.fetches(19);
            rt.r[2] = abi.read32(0x080240D0);
            rt.r[8] = rt.r[2];
            rt.r[1] = abi.read32(rt.r[2] +% 0x0);
            rt.r[0] = abi.read8(rt.r[3] +% 0x3);
            abi.setRegNz(&rt.r[2], rt.r[0] << 1);
            rt.r[6] = abi.read32(0x080240D4);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[2], true);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[3], rt.r[0], true);
            rt.r[2] = abi.read32(0x080240D8);
            rt.cpuAdd(&rt.r[1], rt.r[1], rt.r[2], true);
            rt.cpuAdd(&rt.r[2], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 19;
            }
            continue :blk 18;
        },17 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[5], 0x1);
            rt.r[2] = abi.read32(0x080240DC);
            rt.r[8] = rt.r[2];
            abi.setRegNz(&rt.r[4], 0xC);
            continue :blk 20;
        },18 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[0], rt.r[1] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.setRegNz(&rt.r[0], rt.r[0] << 2);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[4], true);
            abi.setRegNz(&rt.r[1], 0x4);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1);
            abi.setRegNz(&rt.r[1], rt.r[1] & rt.r[0]);
            rt.cpuSub(null, rt.r[1], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 19;
        },19 => {
            abi.fetches(11);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[5]));
            rt.r[3] = rt.r[12];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[3], rt.r[7], rt.r[0], true);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[3] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 21;
        },20 => {
            abi.fetches(8);
            rt.r[3] = rt.r[8];
            rt.r[0] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 22;
        },21 => {
            abi.fetches(16);
            rt.r[2] = abi.read32(0x080240E0);
            rt.r[0] = abi.read32(0x080240E4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[1] = rt.r[8];
            rt.r[2] = abi.read32(rt.r[1] +% 0x0);
            rt.r[4] = abi.read8(rt.r[3] +% 0x3);
            rt.r[3] = abi.read8(rt.r[3] +% 0x2);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 25;
            }
            continue :blk 24;
        },22 => {
            abi.fetches(9);
            abi.setRegNz(&rt.r[0], 0x2);
            rt.r[1] = abi.read8(rt.r[1] +% 0x1);
            abi.setRegNz(&rt.r[0], rt.r[0] & rt.r[1]);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            abi.setRegNz(&rt.r[6], rt.r[0] >> 24);
            rt.cpuSub(null, rt.r[6], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 26;
        },23 => {
            abi.fetches(6);
            rt.cpuAdd(&rt.r[4], rt.r[4], 0xC, true);
            rt.cpuAdd(&rt.r[5], rt.r[5], 0x1, true);
            rt.cpuSub(null, rt.r[5], 0xFF, true);
            if ((rt.CPU_Z or rt.CPU_N != rt.CPU_V)) {
                continue :blk 20;
            }
            continue :blk 27;
        },24 => {
            abi.fetches(14);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[8] = rt.r[0];
            rt.r[1] = abi.read32(0x080240E8);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[1], true);
            rt.r[0] +%= rt.r[8];
            rt.r[0] = abi.read8(rt.r[0] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 14;
            }
            continue :blk 25;
        },25 => {
            abi.fetches(11);
            abi.setRegNz(&rt.r[1], rt.r[4] << 1);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[6], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[0], rt.r[3], true);
            rt.cpuAdd(&rt.r[0], rt.r[2], 0x0, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], 0x12, true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            abi.write8(rt.r[0] +% 0x0, @truncate(rt.r[5]));
            continue :blk 14;
        },26 => {
            abi.fetches(12);
            rt.r[2] = abi.read32(0x080240E0);
            rt.r[0] = abi.read32(0x080240E4);
            rt.r[1] = abi.read32(rt.r[0] +% 0x0);
            abi.setRegNz(&rt.r[0], 0x68);
            rt.r[2] = abi.read16(rt.r[2] +% 0x0);
            abi.setRegNz(&rt.r[0], rt.r[0] *% rt.r[2]);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[0] +% 0x1B);
            rt.cpuSub(null, rt.r[0], 0x2, true);
            if (rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 28;
        },27 => {
            abi.fetches(4);
            if (!abi.call(redrawFullViewportTerrain, 0x080240BB)) return;
            continue :blk 29;
        },28 => {
            abi.fetches(6);
            abi.setRegNz(&rt.r[0], rt.r[5] << 16);
            abi.setRegNz(&rt.r[0], rt.r[0] >> 16);
            if (!abi.call(battle.func_08023D2C, 0x08024063)) return;
            continue :blk 30;
        },29 => {
            abi.fetches(4);
            if (!abi.call(refreshViewportTerrainTiles, 0x080240BF)) return;
            continue :blk 31;
        },30 => {
            abi.fetches(5);
            abi.setRegNz(&rt.r[0], rt.r[0] << 24);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (rt.CPU_Z) {
                continue :blk 33;
            }
            continue :blk 32;
        },31 => {
            abi.fetches(4);
            if (!abi.call(refreshViewportOverlayTiles, 0x080240C3)) return;
            continue :blk 34;
        },32 => {
            abi.fetches(21);
            rt.r[0] = abi.read32(0x080240D0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[7] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[7] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[0] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[3], rt.r[0] << 1);
            rt.r[7] = abi.read32(0x080240D4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.r[1] = abi.read32(0x080240E8);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[1], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            rt.r[0] = abi.read8(rt.r[2] +% 0x0);
            rt.cpuSub(null, rt.r[0], 0x0, true);
            if (!rt.CPU_Z) {
                continue :blk 23;
            }
            continue :blk 33;
        },33 => {
            abi.fetches(18);
            rt.r[0] = abi.read32(0x080240D0);
            rt.r[2] = abi.read32(rt.r[0] +% 0x0);
            rt.r[3] = rt.r[8];
            rt.r[1] = abi.read32(rt.r[3] +% 0x0);
            rt.cpuAdd(&rt.r[1], rt.r[4], rt.r[1], true);
            rt.r[7] = abi.read8(rt.r[1] +% 0x3);
            abi.setRegNz(&rt.r[3], rt.r[7] << 1);
            rt.r[7] = abi.read32(0x080240D4);
            rt.cpuAdd(&rt.r[0], rt.r[2], rt.r[7], true);
            rt.cpuAdd(&rt.r[0], rt.r[0], rt.r[3], true);
            rt.r[1] = abi.read8(rt.r[1] +% 0x2);
            rt.r[0] = abi.read16(rt.r[0] +% 0x0);
            rt.cpuAdd(&rt.r[0], rt.r[1], rt.r[0], true);
            rt.cpuAdd(&rt.r[2], rt.r[2], 0x12, true);
            rt.cpuAdd(&rt.r[2], rt.r[2], rt.r[0], true);
            abi.write8(rt.r[2] +% 0x0, @truncate(rt.r[6]));
            continue :blk 23;
        },34 => {
            abi.fetches(8);
            popRegsSeq(&.{ 3, 4 });
            rt.r[8] = rt.r[3];
            rt.r[9] = rt.r[4];
            popRegsSeq(&.{ 4, 5, 6, 7 });
            popRegsSeq(&.{ 0 });
            rt.r[15] = rt.r[0];
            rt.recompReturn(rt.r[0]);
            return;
        },
        else => unreachable,
    }
}

test "wrapped 2x2 tilemap offset wraps inside 16x16 meta-grid" {
    try std.testing.expectEqual(@as(u16, 0), tileToPx(0));
    try std.testing.expectEqual(@as(u16, 16), tileToPx(1));
    try std.testing.expectEqual(@as(u16, 240), tileToPx(15));
    try std.testing.expectEqual(@as(u32, 0), wrappedTilemapByteOffset(4, 5, 4, 5));
    try std.testing.expectEqual(@as(u32, (2 << 2) + (3 << 7)), wrappedTilemapByteOffset(6, 8, 4, 5));
    try std.testing.expectEqual(@as(u32, (15 << 2)), wrappedTilemapByteOffset(3, 5, 4, 5));
}

test "map typed call bridges have expected inline signatures" {
    inline for (.{ writeTileGridCall, readTileGridCall, queryTileAttrCall, updateTileOverlayCall }) |bridge| {
        const info = @typeInfo(@TypeOf(bridge)).@"fn";
        try std.testing.expectEqual(@as(usize, 1), info.param_types.len);
        try std.testing.expect(info.param_types[0].? == u32);
        try std.testing.expect(info.return_type.? == bool);
    }
    try std.testing.expectEqual(@as(usize, 1), @typeInfo(@TypeOf(initFogVisibilityLayerNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(initFogVisibilityLayerNative)).@"fn".return_type.? == void);
    try std.testing.expectEqual(@as(usize, 0), @typeInfo(@TypeOf(buildMapRowOffsetTableNative)).@"fn".param_types.len);
    try std.testing.expect(@typeInfo(@TypeOf(buildMapRowOffsetTableNative)).@"fn".return_type.? == void);
    try std.testing.expect(@TypeOf(getPropertyIncomeValueNative) == fn (u8) u32);
    try std.testing.expect(@TypeOf(recountAllArmyPropertiesNative) == fn () void);
    try std.testing.expect(@TypeOf(grantActiveArmyTurnIncomeNative) == fn () void);
    try std.testing.expect(@TypeOf(updateArmyFogViewerMasksNative) == fn () void);
    try std.testing.expect(@TypeOf(markFogShroudedDiamondOnReachGridNative) == fn (i16, i16, i16, u8) void);
    try std.testing.expect(@TypeOf(markUnitFogAttackRangeNative) == fn (i16, i16, u32) void);
    try std.testing.expect(@TypeOf(isAlliedSpotterAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(isTileVisibleInFogNative) == fn (u8, u8, u8) u8);
    try std.testing.expect(@TypeOf(isSubmergedUnitVisibleNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(addVisionDiamondToFogLayerNative) == fn (i16, i16, i16, u32, u8, u8) void);
    try std.testing.expect(@TypeOf(applyArmyVisionDiamondNative) == fn (i16, i16, i16, i16, u8) void);
    try std.testing.expect(@TypeOf(applyUnitVisionNative) == fn (u8, u8) void);
    try std.testing.expect(@TypeOf(rebuildArmyFogVisionNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(rebuildAllFogLayersNative) == fn () void);
    try std.testing.expect(@TypeOf(canUnloadCargoAtTileNative) == fn (i16, i16, u32) u8);
    try std.testing.expect(@TypeOf(getCargoUnloadDirectionMaskNative) == fn (i16, i16, u32) u8);
    try std.testing.expect(@TypeOf(canTransportUnloadAnyCargoNative) == fn (u32, i16, i16) u8);
    try std.testing.expect(@TypeOf(canTransportUnloadSlot0Native) == fn (u32, i16, i16) u8);
    try std.testing.expect(@TypeOf(canTransportUnloadSlot1Native) == fn (u32, i16, i16) u8);
    try std.testing.expect(@TypeOf(canActiveUnitLoadAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(canActiveUnitCaptureTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(isOwnedProductionFacilityAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(initDefaultTerrainLookupTableNative) == fn () void);
    try std.testing.expect(@TypeOf(loadCustomMapLayoutNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(loadMapLayoutNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(countMapFactoriesAndCitiesNative) == fn (u32, u32) void);
    try std.testing.expect(@TypeOf(rebuildMapPropertyListsNative) == fn () void);
    try std.testing.expect(@TypeOf(redrawFullViewportTerrainNative) == fn () void);
    try std.testing.expect(@TypeOf(tickMapTerrainAndUnitAnimNative) == fn () void);
    try std.testing.expect(@TypeOf(tickMapShorelineTileAnimNative) == fn () void);
    try std.testing.expect(@TypeOf(drawUnitMapMetaTileNative) == fn (u32, u8, u16, u8, u8, u16, u16, u8) void);
    try std.testing.expect(@TypeOf(drawMapUnitAtTileNative) == fn (u16, u16) void);
    try std.testing.expect(@TypeOf(updateReachabilityHighlightTileNative) == fn (u16, u16) void);
    try std.testing.expect(@TypeOf(drawViewportOverlayTileNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(drawOverlayTerrainRowStripNative) == fn (u16, u16, u16, u16) void);
    try std.testing.expect(@TypeOf(drawOverlayTerrainColStripNative) == fn (u16, u16, u16, u16) void);
    try std.testing.expect(@TypeOf(redrawViewportRowStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(redrawViewportColStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(updateReachabilityRowStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(updateReachabilityColStripNative) == fn (i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollColLeftNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollColRightNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollRowTopNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(redrawScrollRowBottomNative) == fn (i16, i16, i16, i16) void);
    try std.testing.expect(@TypeOf(syncCameraScrollStripsNative) == fn () void);
    try std.testing.expect(@TypeOf(animateTileCursorVramToggleNative) == fn () void);
    try std.testing.expect(@TypeOf(updateCursorAnimProcNative) == fn (u32) void);
    try std.testing.expect(@TypeOf(showReachabilityOverlayNative) == fn (u32, u32, u16) void);
    try std.testing.expect(@TypeOf(drawCursorCornerBracketsNative) == fn (u8, u8, u8, u8) void);
    try std.testing.expect(@TypeOf(drawMapCursorSpriteNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(drawContextMapCursorNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(drawMapCursorIfMenuInactiveNative) == fn (i16, i16, i16) void);
    try std.testing.expect(@TypeOf(easeCursorPxTowardsNative) == fn (i16, i16, u32, u32, u32) void);
    try std.testing.expect(@TypeOf(stepCursorPxTowardsNative) == fn (i16, i16, u32, u32, u32) void);
    try std.testing.expect(@TypeOf(stepAiDpadCursorRepeatNative) == fn () void);
    try std.testing.expect(@TypeOf(stepPlayerDpadCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(stepPathDpadCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(stepCameraTargetTowardsGoalNative) == fn () void);
    try std.testing.expect(@TypeOf(syncCameraScrollRegistersNative) == fn () void);
    try std.testing.expect(@TypeOf(updateCameraFollowCursorNative) == fn () void);
    try std.testing.expect(@TypeOf(toggleCapturedPropertyTileNative) == fn (u16, u16, u8) i16);
    try std.testing.expect(@TypeOf(setCapturedPropertyTileIfLowGroupNative) == fn (u16, u16, u8) i16);
    try std.testing.expect(@TypeOf(setCapturedPropertyTileIfHighGroupNative) == fn (u16, u16, u8) i16);
    try std.testing.expect(@TypeOf(isTileOwnedBaseOrAirportOrPortNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(animateBlinkPaletteSlot14Native) == fn () void);
    try std.testing.expect(@TypeOf(configWeatherFogBlendRegsNative) == fn () void);
    try std.testing.expect(@TypeOf(pushMapEffectOamSpriteNative) == fn (i16, i16, u32) void);
    try std.testing.expect(@TypeOf(drawActiveMapEffectOverlaysNative) == fn () void);
    try std.testing.expect(@TypeOf(animateCaptureFlagPaletteAndTilesNative) == fn () void);
    try std.testing.expect(@TypeOf(updateArmyStatusPalettesNative) == fn () void);
    try std.testing.expect(@TypeOf(openTileInfoScreenOrMapTilesNative) == fn (u16) void);
    try std.testing.expect(@TypeOf(getTileInfoCategoryByteNative) == fn (u16) u8);
    try std.testing.expect(@TypeOf(getTileInfoParamWordNative) == fn (u16) u32);
    try std.testing.expect(@TypeOf(hideUnitAndRemoveVisionNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(revealUnitAndAddVisionNative) == fn (u8) void);
    try std.testing.expect(@TypeOf(hasAlliedUnitAtTileNative) == fn (i16, i16) u8);
    try std.testing.expect(@TypeOf(refreshMapFogAndDisplayNative) == fn () void);
}
